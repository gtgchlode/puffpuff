import ActivityKit
import SwiftUI
import WidgetKit

@main
struct ReefLifeActivityBundle: WidgetBundle {
    var body: some Widget { ReefLifeActivityWidget() }
}

struct ReefLifeActivityWidget: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: ReefLifeActivityAttributes.self) { context in
            let unlimited = !context.isStale && context.state.isUnlimited()
            LifeRefillLockScreen(state:context.state,unlimited:unlimited)
                .activityBackgroundTint(LifeActivityPalette.deep)
                .activitySystemActionForegroundColor(LifeActivityPalette.mint)
        } dynamicIsland: { context in
            let unlimited = !context.isStale && context.state.isUnlimited()
            return DynamicIsland {
                DynamicIslandExpandedRegion(.leading) {
                    LifeActivityMark(unlimited:unlimited).frame(width:70,height:48)
                }
                DynamicIslandExpandedRegion(.trailing) {
                    LifeActivityTime(state:context.state,unlimited:unlimited)
                        .font(.custom("ChalkboardSE-Bold", size: 24, relativeTo: .title2))
                        .foregroundStyle(LifeActivityPalette.mint)
                }
                DynamicIslandExpandedRegion(.bottom) {
                    VStack(spacing: 8) {
                        HStack {
                            Text(unlimited ? "Unlimited lives" : "Lives full")
                            Spacer()
                            Text(unlimited ? "15 minute boost" : "\(context.state.cap)/\(context.state.cap)")
                                .foregroundStyle(LifeActivityPalette.mint)
                        }
                        .font(.custom("ChalkboardSE-Regular", size: 16, relativeTo: .body))
                        LifeActivityProgress(state:context.state,unlimited:unlimited)
                    }.padding(.bottom, 4)
                }
            } compactLeading: {
                LifeActivityMark(unlimited:unlimited).frame(width:32,height:25)
            } compactTrailing: {
                Text(unlimited ? "∞" : "\(context.state.cap)/\(context.state.cap)")
                    .font(.system(size:13,weight:.bold,design:.rounded))
                    .foregroundStyle(LifeActivityPalette.mint)
                    .frame(width:unlimited ? 24:34)
                    .accessibilityLabel(unlimited ? "Unlimited lives" : "\(context.state.cap) lives full")
            } minimal: {
                LifeActivityMark(unlimited:unlimited).frame(width:28,height:26)
                    .accessibilityElement(children: .ignore).accessibilityHidden(false)
                    .accessibilityLabel(unlimited ? "PuffPuff, unlimited lives" : "Lives full")
            }
            .keylineTint(LifeActivityPalette.mint)
        }
    }
}

struct LifeRefillLockScreen: View {
    let state: LifeRefillActivityState
    let unlimited:Bool
    var body: some View {
        HStack(spacing: 12) {
            LifeActivityMark(unlimited:unlimited).frame(width:86,height:66)
            VStack(alignment: .leading, spacing: 7) {
                HStack(alignment: .firstTextBaseline) {
                    Text(unlimited ? "Unlimited lives" : "Lives full")
                        .font(.custom("ChalkboardSE-Bold", size: 20, relativeTo: .headline))
                    Spacer(minLength: 8)
                    LifeActivityTime(state:state,unlimited:unlimited)
                        .font(.system(.title3, design: .rounded).weight(.semibold))
                        .foregroundStyle(LifeActivityPalette.mint)
                }
                LifeActivityProgress(state:state,unlimited:unlimited)
                HStack {
                    Text(unlimited ? "Unlimited Glow lives" : "\(state.cap) of \(state.cap) lives")
                    Spacer(minLength: 8)
                    if unlimited { Text(state.unlimitedUntil,style:.time) }
                }.font(.custom("ChalkboardSE-Regular", size: 13, relativeTo: .caption))
                    .foregroundStyle(LifeActivityPalette.mint)
            }
        }.padding(16).foregroundStyle(.white)
    }
}

private struct LifeActivityMark:View {
    let unlimited:Bool
    var body:some View {
        if unlimited {
            LifeActivityPuffPuff(happy:true)
                .overlay(alignment:.bottomTrailing) {
                    Text("∞").font(.system(size:14,weight:.black,design:.rounded))
                        .foregroundStyle(LifeActivityPalette.mint)
                        .shadow(color:LifeActivityPalette.deep,radius:2)
                }
        } else {
            LifeActivityHeart()
        }
    }
}

private struct LifeActivityTime: View {
    let state: LifeRefillActivityState
    let unlimited:Bool
    var body: some View {
        if unlimited {
            Text(timerInterval:state.timerRange,countsDown:true,showsHours:false)
                .monospacedDigit()
                .accessibilityLabel("Unlimited lives remaining")
                .accessibilityValue(Text(timerInterval:state.timerRange,countsDown:true,showsHours:false))
        } else {
            Text("\(state.cap)/\(state.cap)")
                .accessibilityLabel("All \(state.cap) lives are full")
        }
    }
}

private struct LifeActivityProgress: View {
    let state: LifeRefillActivityState
    let unlimited:Bool
    var body: some View {
        if unlimited {
            ProgressView(timerInterval:state.timerRange,countsDown:false) {EmptyView()} currentValueLabel:{EmptyView()}
                .tint(LifeActivityPalette.mint).accessibilityHidden(true)
        } else {
            ProgressView(value:1).tint(LifeActivityPalette.mint).accessibilityHidden(true)
        }
    }
}

private enum LifeActivityPalette {
    static let deep = Color(red: 0.025, green: 0.17, blue: 0.19)
    static let mint = Color(red: 0.61, green: 0.87, blue: 0.80)
}

/// Exact three life-heart paths/colors from ReefPowerupArt.life / Powerups.af.
/// Kept extension-local so the widget doesn't import gameplay or animation clocks.
private struct LifeActivityHeart: View {
    var body: some View {
        Canvas { context, size in
            var c = context
            c.scaleBy(x: size.width / 100, y: size.height / 100)
            var heart = Path()
            heart.move(to: .init(x: 50, y: 83))
            heart.addCurve(to: .init(x: 14, y: 37), control1: .init(x: 40, y: 77), control2: .init(x: 13, y: 58))
            heart.addCurve(to: .init(x: 50, y: 32), control1: .init(x: 14, y: 17), control2: .init(x: 38, y: 14))
            heart.addCurve(to: .init(x: 86, y: 37), control1: .init(x: 62, y: 14), control2: .init(x: 86, y: 17))
            heart.addCurve(to: .init(x: 50, y: 83), control1: .init(x: 87, y: 58), control2: .init(x: 60, y: 77))
            heart.closeSubpath()
            c.fill(heart, with: .color(.init(red: 0.93725, green: 0.62353, blue: 0.53725)))
            c.stroke(heart, with: .color(.init(red: 0.15686, green: 0.34902, blue: 0.34118)), style: .init(lineWidth: 3, lineCap: .round, lineJoin: .round))
            var glint = Path()
            glint.move(to: .init(x: 24, y: 39))
            glint.addCurve(to: .init(x: 42, y: 33), control1: .init(x: 24, y: 27), control2: .init(x: 36, y: 26))
            c.stroke(glint, with: .color(.init(red: 1, green: 0.94510, blue: 0.78824)), style: .init(lineWidth: 5, lineCap: .round))
            var shade = Path()
            shade.move(to: .init(x: 58, y: 69))
            shade.addCurve(to: .init(x: 77, y: 40), control1: .init(x: 68, y: 61), control2: .init(x: 77, y: 50))
            c.stroke(shade, with: .color(.init(red: 0.77647, green: 0.48627, blue: 0.40784)), style: .init(lineWidth: 4, lineCap: .round))
        }.accessibilityHidden(true)
    }
}

/// Uses the approved Affinity contours directly, shared with the app target.
/// Widget rendering has no animation clock, gameplay state or saved-game access.
private struct LifeActivityPuffPuff: View {
    let happy: Bool
    var body: some View {
        Canvas { context, size in
            let parts = PipPaths.parts(inflation: happy ? 0 : 1).filter { $0.opacity > 0 }
            let bounds = parts.reduce(CGRect.null) { $0.union($1.path.applying($1.transform).boundingRect) }.insetBy(dx: -3, dy: -3)
            let scale = min(size.width / bounds.width, size.height / bounds.height)
            var root = context
            root.translateBy(x: (size.width - bounds.width * scale) / 2, y: (size.height - bounds.height * scale) / 2)
            root.scaleBy(x: scale, y: scale)
            root.translateBy(x: -bounds.minX, y: -bounds.minY)
            for part in parts {
                var layer = root
                layer.concatenate(part.transform)
                layer.opacity = part.opacity
                if let fill = part.fill { layer.fill(part.path, with: .color(color(fill))) }
                if let stroke = part.stroke {
                    layer.stroke(part.path, with: .color(color(stroke)), style: StrokeStyle(lineWidth: part.width, lineCap: .round, lineJoin: .round))
                }
            }
        }.accessibilityHidden(true)
    }
    private func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
}

private struct LifeActivityFriends: View {
    let ready: Bool
    var body: some View {
        GeometryReader { geometry in
            LifeActivityPuffPuff(happy: ready)
                .frame(width: geometry.size.width * 0.88, height: geometry.size.height * 0.8)
                .overlay(alignment: .bottomTrailing) {
                    LifeActivityHeart()
                        .frame(width: geometry.size.height * 0.55, height: geometry.size.height * 0.55)
                        .offset(x: geometry.size.width * 0.12, y: geometry.size.height * 0.18)
                }
        }.accessibilityHidden(true)
    }
}
