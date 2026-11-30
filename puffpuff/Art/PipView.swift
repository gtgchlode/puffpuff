import SwiftUI

struct PipView: View {
    var paused = false
    var happy = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        ReefClock(period: PipChoreography.period, paused: paused, frameInterval: 1.0 / 30) { time in
            PipPoseArtwork(inflation: happy ? 0 : 1, joy: happy ? 1 : 0, time: time)
                .animation(reduceMotion ? nil : .timingCurve(0.23, 1, 0.32, 1, duration: 0.7), value: happy)
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(happy ? "PuffPuff, relaxed and smiling" : "PuffPuff, a puffed-up golden pufferfish")
        .allowsHitTesting(false)
    }
}

struct PipPoseArtwork: View, Animatable {
    var inflation: Double
    var joy: Double
    var time = 0.0
    var resting = 0.0
    var animatableData: AnimatablePair<AnimatablePair<Double,Double>,Double> {
        get {AnimatablePair(AnimatablePair(inflation,joy),resting)}
        set {inflation=newValue.first.first;joy=newValue.first.second;resting=newValue.second}
    }
    var body: some View {
        Canvas { context, size in
            PipRenderer.drawPose(in: context, size: size, time: time, inflation: inflation, joy: joy, resting: resting)
        }
    }
}

enum PipRenderer {
    static let outline: UInt32 = 0x292119
    static let gold: UInt32 = 0xD99C3B
    static let cream: UInt32 = 0xFFE29A
    static let green: UInt32 = 0x69BF45

    static func draw(in context: GraphicsContext, size: CGSize, time: Double, puff: Double = 1, happy: Bool = false) {
        drawPose(in: context, size: size, time: time, inflation: happy ? 0 : puff, joy: happy ? 1 : 0)
    }

    static func drawPose(in context: GraphicsContext, size: CGSize, time: Double, inflation: Double, joy: Double, chew: Double = 0, resting: Double = 0) {
        var root = context
        let scale = min(size.width / 320, size.height / 270)
        root.translateBy(x: (size.width - 320 * scale) / 2, y: (size.height - 270 * scale) / 2)
        root.scaleBy(x: scale, y: scale)
        let wave = ReefMotion.wave(time, period: PipChoreography.breathPeriod)
        root.fill(PipPaths.ellipse(172, 249, 60 - wave * 2, 5.5), with: .color(color(0x206C69).opacity(0.15)))
        root.translateBy(x: 173, y: 144 + wave * 1.8)
        root.rotate(by: .degrees(1.1 * ReefMotion.wave(time, period: 8000)))
        root.scaleBy(x: 1 - 0.004 * wave, y: 1 + 0.006 * wave)
        root.translateBy(x: -173, y: -144)
        for part in parts(time: time*(1-resting*0.85), inflation: inflation, joy: joy, chew: chew, resting: resting) {
            var layer = root
            layer.concatenate(part.transform)
            layer.opacity = part.opacity
            if let fill = part.fill { layer.fill(part.path, with: .color(color(fill))) }
            if let stroke = part.stroke {
                layer.stroke(part.path, with: .color(color(stroke)), style: StrokeStyle(lineWidth: part.width, lineCap: .round, lineJoin: .round))
            }
        }
    }

    // Official Affinity paths are the resting pose; motion is added relative to it.
    static func parts(time: Double = 0, inflation: Double, joy: Double, chew: Double = 0, resting: Double = 0) -> [PipVectorPart] {
        let artwork = PipPaths.parts(inflation: inflation)
        let lid = max(resting,ReefMotion.track(time, PipChoreography.blink))
        let look = (ReefMotion.track(time, PipChoreography.look)
                    - ReefMotion.track(0, PipChoreography.look)) * 0.55 * (1-resting)
        let eyeBounds = Dictionary(uniqueKeysWithValues: artwork.compactMap { part -> (String, CGRect)? in
            guard part.name == "left-eye-white" || part.name == "right-eye-white" else { return nil }
            let bounds = part.path.applying(part.transform).boundingRect
            return (part.name.hasPrefix("left") ? "left" : "right", bounds)
        })
        func waveDelta(period: Double, phase: Double = 0) -> Double {
            ReefMotion.wave(time, period: period, phase: phase) - ReefMotion.wave(0, period: period, phase: phase)
        }
        return artwork.filter { $0.opacity > 0 }.flatMap { original -> [PipVectorPart] in
            var part = original
            if chew>0 && (part.name.contains("mouth") || part.name.contains("smile")) {
                let b=part.path.applying(part.transform).boundingRect
                part.transform=part.transform.concatenating(CGAffineTransform(translationX:b.midX,y:b.midY).scaledBy(x:1+chew*0.07,y:1-chew*0.35).translatedBy(x:-b.midX,y:-b.midY))
            }
            var attachment: CGPoint?
            var degrees = 0.0
            if part.name == "tail" {
                attachment = CGPoint(x: 105, y: 154)
                degrees = 5 * waveDelta(period: 4000, phase: -110.0 / 4000)
            } else if part.name.hasPrefix("left-side-fin") {
                attachment = .zero
                degrees = 5 * waveDelta(period: 2000, phase: 0.505)
            } else if part.name.hasPrefix("right-side-fin") {
                attachment = CGPoint(x: 252, y: 164)
                degrees = (4 + 3 * joy) * waveDelta(period: 2000, phase: 0.1)
            }
            if let attachment {
                let anchor = attachment.applying(part.transform)
                part.transform = part.transform.concatenating(pivot(x: anchor.x, y: anchor.y, degrees: degrees))
            }
            for side in ["left", "right"] {
                let eyeLayer = part.name.hasPrefix("\(side)-eye-") || part.name == "\(side)-iris" || part.name == "\(side)-pupil"
                guard eyeLayer, let bounds = eyeBounds[side] else { continue }
                let center = CGPoint(x: bounds.midX, y: bounds.midY)
                let closed = min(1, max(0, (lid - 0.7) / 0.3))
                part.opacity *= 1 - closed
                if part.name == "\(side)-eye-white", closed > 0 {
                    let eyelid = PipVectorPart(name: "\(side)-closed-eye",
                        path: closedEyePath(in: bounds, resting: resting),
                        fill: nil, stroke: outline, width: 3.1, opacity: closed)
                    let blink = CGAffineTransform(translationX: center.x, y: center.y)
                        .scaledBy(x: 1, y: 1 - lid * 0.96).translatedBy(x: -center.x, y: -center.y)
                    part.transform = part.transform.concatenating(blink)
                    return closed >= 1 ? [eyelid] : [part, eyelid]
                }
                if closed >= 1 { return [] }
                if part.name != "\(side)-eye-white" {
                    part.transform = part.transform.concatenating(CGAffineTransform(translationX: look, y: 0))
                }
                let blink = CGAffineTransform(translationX: center.x, y: center.y)
                    .scaledBy(x: 1, y: 1 - lid * 0.96).translatedBy(x: -center.x, y: -center.y)
                part.transform = part.transform.concatenating(blink)
            }
            return [part]
        }
    }

    /// A single rounded lid replaces the whole eye at closure. Keep the curve
    /// inside the authored eye footprint; no iris, white or glint slivers remain.
    static func closedEyePath(in bounds: CGRect, resting: Double) -> Path {
        let rest = min(1, max(0, resting))
        let y = bounds.midY + bounds.height * 0.03 * rest
        var lid = Path()
        lid.move(to: CGPoint(x: bounds.minX + bounds.width * 0.12, y: y))
        lid.addCurve(to: CGPoint(x: bounds.maxX - bounds.width * 0.12, y: y),
                     control1: CGPoint(x: bounds.minX + bounds.width * 0.29, y: y + bounds.height * (0.13 + 0.08 * rest)),
                     control2: CGPoint(x: bounds.maxX - bounds.width * 0.29, y: y + bounds.height * (0.13 + 0.08 * rest)))
        return lid
    }

    static func color(_ hex: UInt32) -> Color {
        Color(red: Double((hex >> 16) & 255) / 255, green: Double((hex >> 8) & 255) / 255, blue: Double(hex & 255) / 255)
    }
    private static func pivot(x: Double, y: Double, degrees: Double) -> CGAffineTransform {
        CGAffineTransform(translationX: x, y: y).rotated(by: degrees * .pi / 180).translatedBy(x: -x, y: -y)
    }
}

/// Shared sleep cue for PuffPuff and any visiting friend. Its clock belongs to
/// the room, and a fixed pair of bubbles remains legible with Reduce Motion.
struct ReefSleepBubbles: View {
    let time: Double
    var moving = true
    var seed = 0.0

    var body: some View {
        Canvas { context, size in
            var root = context
            root.scaleBy(x: size.width / 80, y: size.height / 100)
            for index in 0..<(moving ? 3 : 2) {
                let phase = moving
                    ? (time / 4800 + Double(index) / 3 + seed).truncatingRemainder(dividingBy: 1)
                    : 0.22 + Double(index) * 0.44
                let opacity = moving ? min(1, phase / 0.16, (1 - phase) / 0.22) : 0.85
                let radius = 7 + phase * 5
                let x = 22 + phase * 32 + (moving ? sin(phase * .pi * 2) * 3 : 0)
                let y = 83 - phase * 66
                let circle = Path(ellipseIn: .init(x: x-radius, y: y-radius, width: radius*2, height: radius*2))
                var bubble = root
                bubble.opacity = opacity
                bubble.fill(circle, with: .color(.init(red: 0.91, green: 0.98, blue: 0.94).opacity(0.92)))
                bubble.stroke(circle, with: .color(PipRenderer.color(0x659D95)), lineWidth: 1.5)
                // Draw an upright little Z; mirroring a swimmer must not reverse it.
                let half = radius * 0.36
                var z = Path()
                z.move(to: .init(x: x-half, y: y-half))
                z.addLine(to: .init(x: x+half, y: y-half))
                z.addLine(to: .init(x: x-half, y: y+half))
                z.addLine(to: .init(x: x+half, y: y+half))
                bubble.stroke(z, with: .color(PipRenderer.color(0x315D5A)),
                              style: StrokeStyle(lineWidth: 1.7, lineCap: .round, lineJoin: .round))
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
    }
}
