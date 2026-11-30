import SwiftUI

#if os(iOS)
import ActivityKit
import OSLog
import UserNotifications

enum ReefNotificationSettings {
    static let fullLivesEnabledKey = "puffpuff.fullLivesNotificationsEnabled"
}

/// Watches committed saves, rather than transient debits that may roll back.
struct ReefLifeActivityLifecycle: ViewModifier {
    @Environment(ReefStore.self) private var store
    @Environment(\.scenePhase) private var scenePhase
    @State private var controller = ReefLifeActivityController()
    @State private var fullLifeNotifications = LifeFullNotificationController()
    @AppStorage(ReefNotificationSettings.fullLivesEnabledKey) private var fullLifeNotificationsEnabled = true

    private struct RefreshKey: Equatable {
        let savedAt: Date?
        let blocked: Bool
        let failed: Bool
        let phase: ScenePhase
        let notificationsEnabled: Bool
    }

    func body(content: Content) -> some View {
        content
            .task(id: RefreshKey(savedAt: store.progress.savedAt, blocked: store.isSaveBlocked,
                                 failed: store.lastSaveFailed, phase: scenePhase,
                                 notificationsEnabled: fullLifeNotificationsEnabled)) {
                if scenePhase == .active { store.refreshLives() }
                synchronize()
                guard scenePhase == .active, !store.isSaveBlocked, !store.lastSaveFailed else { return }
                let supplies = store.progress.supplies
                // A single cancellable deadline; no polling or background execution claim.
                let deadline = supplies.unlimited() ? supplies.unlimitedUntil : supplies.nextLifeAt
                guard let deadline else { return }
                do {
                    try await Task.sleep(for: .seconds(max(0.1, deadline.timeIntervalSinceNow)))
                    try Task.checkCancellation()
                    store.refreshLives()
                    synchronize()
                } catch { /* Save changes, scene changes and dismissal cancel the wait. */ }
            }
            .task {
                for await _ in ActivityAuthorizationInfo().activityEnablementUpdates {
                    guard !Task.isCancelled else { return }
                    synchronize()
                }
            }
    }

    @MainActor private func synchronize() {
        let supplies = store.progress.supplies
        let state = !store.isSaveBlocked && !store.lastSaveFailed && supplies.unlimited()
            ? LifeRefillActivityState(lives:supplies.lives,cap:BloomSupplies.lifeCap,
                nextLifeAt:supplies.nextLifeAt,unlimitedUntil:supplies.unlimitedUntil,
                refillInterval:BloomSupplies.refillInterval,boostDuration:BloomSupplies.boostDuration)
            : nil
        controller.synchronize(state, canStart: scenePhase == .active)
        fullLifeNotifications.synchronize(
            lives:supplies.lives,cap:BloomSupplies.lifeCap,
            fullAt:!store.isSaveBlocked && !store.lastSaveFailed ? supplies.fullAt:nil,
            unlimited:supplies.unlimited(),
            enabled:fullLifeNotificationsEnabled && !store.isSaveBlocked && !store.lastSaveFailed)
    }
}

@MainActor final class ReefLifeActivityController {
    private struct Request {
        let state: LifeRefillActivityState?
        let canStart: Bool
    }
    private var pending: Request?
    private var worker: Task<Void, Never>?
    private var failedRequest: LifeRefillActivityState?
    private let defaults: UserDefaults
    private let logger = Logger(subsystem: Bundle.main.bundleIdentifier ?? "puffpuff", category: "LifeActivity")
    private static let lastDeadlineKey = "puffpuff.lifeActivity.lastStartedDeadline"

    init(defaults: UserDefaults = .standard) { self.defaults = defaults }

    func synchronize(_ state: LifeRefillActivityState?, canStart: Bool) {
        if !canStart { failedRequest = nil } // Retry a transient request failure on the next foreground.
        pending = Request(state: state, canStart: canStart)
        guard worker == nil else { return }
        // One writer coalesces rapid save/scene changes; old async updates can't win a race.
        worker = Task {
            while let request = pending {
                pending = nil
                await apply(request)
            }
            worker = nil
        }
    }

    private func apply(_ request: Request) async {
        let activities = Activity<ReefLifeActivityAttributes>.activities
        guard let state = request.state, ActivityAuthorizationInfo().areActivitiesEnabled else {
            let endedByUs = activities.contains { $0.activityState == .active || $0.activityState == .stale }
            for activity in activities { await activity.end(nil, dismissalPolicy: .immediate) }
            failedRequest = nil
            // A boost or save error can end the display. Let it return after
            // recovery, but preserve a person's own dismissal marker.
            if endedByUs { defaults.removeObject(forKey: Self.lastDeadlineKey) }
            return
        }
        let content = ActivityContent(state: state, staleDate: state.unlimitedUntil)
        let current = activities.first { $0.activityState == .active || $0.activityState == .stale }
        for duplicate in activities where duplicate.id != current?.id
            && (duplicate.activityState == .active || duplicate.activityState == .stale) {
            await duplicate.end(nil, dismissalPolicy: .immediate)
        }
        // A newer saved balance may have arrived while ending duplicates.
        guard pending == nil else { return }
        if let current {
            if current.content.state != state { await current.update(content) }
            defaults.set(state.unlimitedUntil, forKey: Self.lastDeadlineKey)
            failedRequest = nil
            return
        }
        guard request.canStart, state.isUnlimited(), failedRequest != state else { return }
        // Respect a person's dismissal, including across a process relaunch.
        guard defaults.object(forKey: Self.lastDeadlineKey) as? Date != state.unlimitedUntil else { return }
        do {
            _ = try Activity.request(attributes: ReefLifeActivityAttributes(), content: content, pushType: nil)
            defaults.set(state.unlimitedUntil, forKey: Self.lastDeadlineKey)
            failedRequest = nil
        } catch {
            failedRequest = state
            logger.error("Life refill activity unavailable: \(error.localizedDescription, privacy: .public)")
        }
    }
}

@MainActor final class LifeFullNotificationController {
    private struct Request {
        let lives:Int
        let cap:Int
        let fullAt:Date?
        let unlimited:Bool
        let enabled:Bool
    }
    private let center:UNUserNotificationCenter
    private let notificationDelegate=LifeFullNotificationDelegate()
    private let logger=Logger(subsystem:Bundle.main.bundleIdentifier ?? "puffpuff",category:"LifeNotification")
    private var pending:Request?
    private var worker:Task<Void,Never>?
    private static let identifier="puffpuff.full-lives"
    private static let scheduledAtKey="puffpuff.fullLives.notificationAt"
    private let defaults:UserDefaults = .standard

    init(center:UNUserNotificationCenter = .current()) {
        self.center=center
        center.delegate=notificationDelegate
    }

    func synchronize(lives:Int,cap:Int,fullAt:Date?,unlimited:Bool,enabled:Bool) {
        pending=Request(lives:lives,cap:cap,fullAt:fullAt,unlimited:unlimited,enabled:enabled)
        guard worker == nil else{return}
        worker=Task {
            while let request=pending {
                pending=nil
                await apply(request)
            }
            worker=nil
        }
    }

    private func apply(_ request:Request) async {
        guard request.enabled,!request.unlimited else {
            cancelPending()
            return
        }
        if request.lives >= request.cap {
            // Keep an already-due notice so a foreground refresh cannot race and cancel it.
            if let scheduled=defaults.object(forKey:Self.scheduledAtKey) as? Date,scheduled <= Date(){return}
            cancelPending()
            return
        }
        guard let fullAt=request.fullAt else {cancelPending();return}
        let settings=await center.notificationSettings()
        var authorized=settings.authorizationStatus == .authorized
            || settings.authorizationStatus == .provisional
            || settings.authorizationStatus == .ephemeral
        if settings.authorizationStatus == .notDetermined {
            do {
                authorized=try await center.requestAuthorization(options:[.alert,.sound])
            } catch {
                logger.error("Notification permission request failed: \(error.localizedDescription,privacy:.public)")
            }
        }
        guard authorized else {
            cancelPending()
            return
        }
        // A newer balance may have arrived while the permission sheet was open.
        guard pending == nil else{return}
        let content=UNMutableNotificationContent()
        content.title="PuffPuff is ready!"
        content.body="All \(request.cap) Glow lives are full. Dive back in whenever you’re ready."
        content.sound = .default
        let delay=max(1,fullAt.timeIntervalSinceNow)
        let trigger=UNTimeIntervalNotificationTrigger(timeInterval:delay,repeats:false)
        let notification=UNNotificationRequest(identifier:Self.identifier,content:content,trigger:trigger)
        do {
            try await center.add(notification)
            defaults.set(fullAt,forKey:Self.scheduledAtKey)
        } catch {
            logger.error("Full-lives notification could not be scheduled: \(error.localizedDescription,privacy:.public)")
        }
    }

    private func cancelPending() {
        center.removePendingNotificationRequests(withIdentifiers:[Self.identifier])
        center.removeDeliveredNotifications(withIdentifiers:[Self.identifier])
        defaults.removeObject(forKey:Self.scheduledAtKey)
    }

}

private final class LifeFullNotificationDelegate:NSObject,UNUserNotificationCenterDelegate {
    func userNotificationCenter(_ center:UNUserNotificationCenter,willPresent notification:UNNotification,
                               withCompletionHandler completionHandler:@escaping (UNNotificationPresentationOptions)->Void) {
        completionHandler([.banner,.sound])
    }
}
#else
/// ActivityKit is iOS-only here; macOS 14 keeps the same life/save behavior.
struct ReefLifeActivityLifecycle: ViewModifier {
    func body(content: Content) -> some View { content }
}
#endif
