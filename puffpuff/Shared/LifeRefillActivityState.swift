import Foundation

/// Display-only snapshot. The activity never grants a life or writes a game save.
struct LifeRefillActivityState: Codable, Hashable {
    let lives: Int
    let cap: Int
    let nextLifeAt: Date?
    let refillInterval: TimeInterval
    let unlimitedUntil: Date
    let boostDuration: TimeInterval

    init?(lives: Int, cap: Int, nextLifeAt: Date?, unlimitedUntil: Date?,
          refillInterval: TimeInterval, boostDuration: TimeInterval, now: Date = Date()) {
        guard cap > 0, lives >= cap, nextLifeAt == nil,
              refillInterval.isFinite, refillInterval > 0,
              boostDuration.isFinite, boostDuration > 0,
              let unlimitedUntil,
              unlimitedUntil.timeIntervalSinceReferenceDate.isFinite,
              unlimitedUntil > now else { return nil }
        self.lives = lives
        self.cap = cap
        self.nextLifeAt = nextLifeAt
        self.refillInterval = refillInterval
        self.unlimitedUntil = unlimitedUntil
        self.boostDuration = boostDuration
    }

    private enum CodingKeys: String, CodingKey {
        case lives, cap, nextLifeAt, refillInterval, unlimitedUntil, boostDuration
    }

    init(from decoder: Decoder) throws {
        let values = try decoder.container(keyedBy: CodingKeys.self)
        // Older refill activities decode safely and are ended by the app on sync.
        lives = try values.decodeIfPresent(Int.self, forKey: .lives) ?? 0
        cap = try values.decodeIfPresent(Int.self, forKey: .cap) ?? 5
        nextLifeAt = try values.decodeIfPresent(Date.self, forKey: .nextLifeAt)
        refillInterval = try values.decode(TimeInterval.self, forKey: .refillInterval)
        unlimitedUntil = try values.decodeIfPresent(Date.self, forKey: .unlimitedUntil) ?? .distantPast
        boostDuration = try values.decodeIfPresent(TimeInterval.self, forKey: .boostDuration) ?? 15 * 60
    }

    var timerRange: ClosedRange<Date> {
        // An expired boost must produce a stopped timer, not an invalid range.
        min(Date(), unlimitedUntil)...unlimitedUntil
    }

    func isUnlimited(at now: Date = Date()) -> Bool { now < unlimitedUntil }
}

#if os(iOS)
import ActivityKit

struct ReefLifeActivityAttributes: ActivityAttributes {
    typealias ContentState = LifeRefillActivityState
}
#endif
