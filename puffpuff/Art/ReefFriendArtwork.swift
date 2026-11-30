import SwiftUI

enum ReefFriendPose { case front, threeQuarter }

enum ReefFriendCharacter: CaseIterable {
    case bailey, babyTurtle, mamaTurtle, seabiscuit

    func layers(for pose: ReefFriendPose) -> [ReefFriendLayer] {
        if pose == .threeQuarter {
            switch self {
            case .bailey: return ReefFriendPaths.baileyThreeQuarter
            case .babyTurtle: return ReefFriendPaths.babyTurtleThreeQuarter
            case .mamaTurtle: return ReefFriendPaths.mamaTurtleThreeQuarter
            case .seabiscuit: return ReefFriendPaths.seabiscuitThreeQuarter
            }
        }
        switch self {
        case .bailey: return ReefFriendPaths.bailey
        case .babyTurtle: return ReefFriendPaths.babyTurtle
        case .mamaTurtle: return ReefFriendPaths.mamaTurtle
        case .seabiscuit: return ReefFriendPaths.seabiscuit
        }
    }
    func bounds(for pose: ReefFriendPose) -> CGRect {
        if pose == .threeQuarter {
            switch self {
            case .bailey: return CGRect(x: 15, y: 80, width: 276, height: 152)
            case .babyTurtle: return CGRect(x: 35, y: 80, width: 240, height: 164)
            case .mamaTurtle: return CGRect(x: 18, y: 40, width: 260, height: 228)
            case .seabiscuit: return CGRect(x: 76, y: 13, width: 180, height: 280)
            }
        }
        switch self {
        case .bailey: return CGRect(x: 32, y: 32, width: 236, height: 236)
        case .babyTurtle: return CGRect(x: 58, y: 52, width: 184, height: 188)
        case .mamaTurtle: return CGRect(x: 20, y: 13, width: 260, height: 262)
        case .seabiscuit: return CGRect(x: 68, y: 13, width: 164, height: 280)
        }
    }
    func headCenter(for pose: ReefFriendPose) -> CGPoint {
        if pose == .threeQuarter {
            switch self {
            case .bailey: return CGPoint(x: 220, y: 151)
            case .babyTurtle: return CGPoint(x: 206, y: 150)
            case .mamaTurtle: return CGPoint(x: 216, y: 99)
            case .seabiscuit: return CGPoint(x: 169, y: 97)
            }
        }
        switch self {
        case .bailey: return CGPoint(x: 150, y: 159)
        case .babyTurtle: return CGPoint(x: 150, y: 155)
        case .mamaTurtle: return CGPoint(x: 150, y: 84)
        case .seabiscuit: return CGPoint(x: 150, y: 94)
        }
    }
    var leftFinRoot: CGPoint {
        switch self {
        case .bailey: CGPoint(x: 95, y: 161)
        case .babyTurtle: CGPoint(x: 114, y: 189)
        case .mamaTurtle: CGPoint(x: 112, y: 181)
        case .seabiscuit: CGPoint(x: 123, y: 164)
        }
    }
    var isTurtle: Bool { self == .babyTurtle || self == .mamaTurtle }
}

/// One continuous, articulated pose, using PuffPuff's clock and choreography.
/// Travel belongs to the scene: this view never orbits or swaps in another drawing.
struct ReefFriendSprite: View, Animatable {
    let character: ReefFriendCharacter
    let width: CGFloat
    let time: Double
    var moving = true
    var seed = 0.0
    var heading = 0.0
    var effort = 0.0
    var pose: ReefFriendPose = .threeQuarter
    /// PuffPuff's canvas width in the same scene, after the room/camera scale.
    var outlineReferenceWidth: CGFloat? = nil
    var facing = 1.0
    var resting = 0.0
    var animatableData: Double {
        get {resting}
        set {resting=newValue}
    }
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        Canvas { context, size in
            ReefFriendRenderer.draw(in: context, size: size, character: character,
                                    time: time, moving: moving && !reduceMotion,
                                    seed: seed, heading: heading, effort: effort, pose: pose,
                                    outlineReferenceWidth: outlineReferenceWidth, facing: facing, resting: resting)
        }
        .frame(width: width, height: width * character.bounds(for: pose).height / character.bounds(for: pose).width)
    }
}

enum ReefFriendRenderer {
    // Match the official resting body's screen-space ink weight. Character
    // crops and proportions differ, so their own drawing scale is not a shared
    // stroke scale. Read PuffPuff's authored width rather than changing his art.
    private static let puffInk = PipPaths.parts(inflation: 0)
    private static let puffBodyWidth = puffInk.first(where: { $0.name == "body" })?.width ?? 4.6
    private static let puffOutlinePerPoint = puffBodyWidth / 320
    private static let puffFinRatio = (puffInk.first(where: { $0.name == "right-side-fin" })?.width ?? 3.2) / puffBodyWidth
    private static let puffTailRatio = (puffInk.first(where: { $0.name == "tail" })?.width ?? 4.2) / puffBodyWidth

    static func draw(in context: GraphicsContext, size: CGSize, character: ReefFriendCharacter,
                     time: Double, moving: Bool = true, seed: Double = 0,
                     heading: Double = 0, effort: Double = 0, pose: ReefFriendPose = .threeQuarter,
                     outlineReferenceWidth: CGFloat? = nil, facing: Double = 1, resting: Double = 0) {
        let bounds = character.bounds(for: pose)
        let artwork = character.layers(for: pose)
        let hasSeparateOutline = artwork.contains(where: { $0.name == "body-outline" })
        let scale = min(size.width / bounds.width, size.height / bounds.height)
        let outlineWidth = (outlineReferenceWidth ?? size.width) * puffOutlinePerPoint / max(scale, 0.001)
        var root = context
        let facingSign = facing < 0 ? -1.0 : 1.0
        if facingSign < 0 {
            // Mirror the same articulated pose, exactly as PuffPuff does.
            // Never collapse its width or swap to a separate profile drawing.
            root.translateBy(x: size.width, y: 0)
            root.scaleBy(x: -1, y: 1)
        }
        root.translateBy(x: (size.width - bounds.width * scale) / 2,
                         y: (size.height - bounds.height * scale) / 2)
        root.scaleBy(x: scale, y: scale)
        root.translateBy(x: -bounds.minX, y: -bounds.minY)

        let t = moving ? (time*(1-resting*0.85) + seed * 587).truncatingRemainder(dividingBy: PipChoreography.period) : 0
        let breath = moving ? ReefMotion.wave(t, period: PipChoreography.breathPeriod) : 0
        let direction = moving ? min(1, max(-1, heading)) * facingSign : 0
        let push = moving ? min(1, max(0, effort)) : 0
        let roll = moving ? ReefMotion.wave(t, period: 8000) * 1.1 - direction * 2.5 : 0
        root.concatenate(pivot(CGPoint(x: bounds.midX, y: bounds.midY), degrees: roll,
                               sx: 1 - breath * 0.004, sy: 1 + breath * 0.006))
        root.translateBy(x: 0, y: breath * 1.8)

        let blink = max(resting,moving ? ReefMotion.track(t, PipChoreography.blink) : 0)
        let glance = moving ? ((ReefMotion.track(t, PipChoreography.look) - 2) * 0.55 + direction * 1.5) * (1-resting) : 0
        let eyes = artwork.filter { $0.name.hasSuffix("eye-warm-white") }
        let head = character.headCenter(for: pose)
        // The head and all its markings stay attached. A small lean suggests a
        // direction without hiding the face or cutting to the profile artwork.
        let headMotion = pivot(head, degrees: character == .bailey ? 0 : breath * 0.65,
                               sx: 1 - abs(direction) * 0.025)
            .concatenating(CGAffineTransform(translationX: direction * 2.5,
                                           y: character == .bailey ? 0 : breath * 0.7))

        for part in artwork {
            var layer = root
            let name = part.name
            if part.joint?.kind == .head || (pose == .front && isHeadLayer(name, character: character)) {
                layer.concatenate(headMotion)
            }
            if let joint = part.joint, joint.kind != .head {
                let period = character.isTurtle || joint.kind == .tail || joint.kind == .dorsal ? 4000.0 : PipChoreography.finPeriod
                let phase: Double = joint.kind == .farFin ? 0.12 : joint.kind == .backFin ? 0.23 : 0
                let wave = moving ? ReefMotion.wave(t, period: period, phase: phase) : 0
                let sign = joint.kind == .farFin ? -1.0 : 1.0
                let amplitude: Double = joint.kind == .dorsal ? 3 : joint.kind == .tail ? 5 : character.isTurtle ? 9 : 6
                layer.concatenate(pivot(joint.anchor, degrees: sign * wave * (amplitude + push * 3),
                                        sx: 1 + wave * (joint.kind == .tail ? 0.025 : 0.04)))
            } else if name.hasPrefix("left-fin") || name.hasPrefix("right-fin") ||
                name.hasPrefix("left-flipper") || name.hasPrefix("right-flipper") {
                let left = name.hasPrefix("left-")
                let sign = left ? 1.0 : -1.0
                let anchor = character.leftFinRoot
                let finRoot = CGPoint(x: left ? anchor.x : 300 - anchor.x, y: anchor.y)
                let period = character.isTurtle ? 4000.0 : PipChoreography.finPeriod
                let stroke = moving ? ReefMotion.wave(t, period: period, phase: left ? 0 : 0.12) : 0
                let amplitude = character.isTurtle ? 9.0 : 6.0
                layer.concatenate(pivot(finRoot, degrees: sign * stroke * (amplitude + push * 4),
                                        sx: 1 + stroke * 0.045 - sign * direction * 0.035))
            } else if name == "top-fin" || name == "lower-fin" {
                let top = name == "top-fin"
                let sway = moving ? ReefMotion.wave(t, period: 4000, phase: top ? 0.08 : 0.22) : 0
                layer.concatenate(pivot(CGPoint(x: 150, y: top ? 80 : 225), degrees: sway * 3))
            }
            if let eye = eyes.first(where: { name.hasPrefix($0.name.replacingOccurrences(of: "-warm-white", with: "")) }) {
                let b = eye.path.boundingRect
                // Let a smooth lid take over at the end of the blink. Flattened
                // iris/glint layers otherwise leave bright, jagged slivers.
                let closed = min(1, max(0, (blink - 0.7) / 0.3))
                if closed > 0, name.hasSuffix("warm-white") {
                    let lid = PipRenderer.closedEyePath(in: b, resting: resting)
                    var eyelid = layer
                    eyelid.opacity *= closed
                    eyelid.stroke(lid, with: .color(PipRenderer.color(0x111510)),
                                  style: StrokeStyle(lineWidth: outlineWidth * 0.65, lineCap: .round))
                }
                if closed >= 1 { continue }
                layer.opacity *= 1 - closed
                layer.concatenate(pivot(CGPoint(x: b.midX, y: b.midY), sy: 1 - blink * 0.96))
                if !name.hasSuffix("warm-white") { layer.translateBy(x: glance, y: 0) }
            }
            let path = character == .seabiscuit && name == "body-and-curled-tail" && moving
                ? curledTail(part.path, amount: ReefMotion.wave(t, period: 4000) * 2.5)
                : part.path
            if let clip = part.clip { layer.clip(to: clip) }
            if let paint = part.fill {
                switch paint {
                case .solid(let hex): layer.fill(path, with: .color(PipRenderer.color(hex)))
                case .vertical(let top, let bottom):
                    let b = part.path.boundingRect
                    layer.fill(path, with: .linearGradient(
                        Gradient(colors: [PipRenderer.color(top), PipRenderer.color(bottom)]),
                        startPoint: CGPoint(x: b.midX, y: b.minY), endPoint: CGPoint(x: b.midX, y: b.maxY)))
                }
            }
            if let stroke = part.stroke, !(name == "body" && hasSeparateOutline) {
                // The friends' structural contours use 3.8–4 source units.
                // Keep finer facial marks proportional, and leave colored
                // highlights/veins at their authored widths.
                let ratio: Double
                if name == "tail" || name == "tail-outline" { ratio = puffTailRatio }
                else if name.hasSuffix("-fin") || name.hasSuffix("-flipper") { ratio = puffFinRatio }
                else { ratio = min(1, part.width / 3.8) }
                let width = stroke == 0x111510 ? outlineWidth * ratio : part.width
                layer.stroke(path, with: .color(PipRenderer.color(stroke)),
                             style: StrokeStyle(lineWidth: width, lineCap: .round, lineJoin: .round))
            }
        }
    }

    private static func isHeadLayer(_ name: String, character: ReefFriendCharacter) -> Bool {
        name.contains("eye-") || name.contains("cheek") || name == "smile" ||
        name.contains("glint") && (name.hasPrefix("head") || name.hasPrefix("forehead")) ||
        (character != .bailey && (name == "head" || name.hasPrefix("crown") ||
                                  name == "front-snout" || name.contains("nostril")))
    }

    private static func pivot(_ point: CGPoint, degrees: Double = 0,
                              sx: Double = 1, sy: Double = 1) -> CGAffineTransform {
        CGAffineTransform(translationX: point.x, y: point.y)
            .rotated(by: degrees * .pi / 180).scaledBy(x: sx, y: sy)
            .translatedBy(x: -point.x, y: -point.y)
    }

    private static func curledTail(_ original: Path, amount: Double) -> Path {
        // Bend only the lower tail, continuously through its existing contours.
        func bend(_ p: CGPoint) -> CGPoint {
            let t = min(1, max(0, (p.y - 205) / 75))
            return CGPoint(x: p.x + amount * t * t, y: p.y)
        }
        var path = Path()
        original.cgPath.applyWithBlock { pointer in
            let e = pointer.pointee
            switch e.type {
            case .moveToPoint: path.move(to: bend(e.points[0]))
            case .addLineToPoint: path.addLine(to: bend(e.points[0]))
            case .addQuadCurveToPoint: path.addQuadCurve(to: bend(e.points[1]), control: bend(e.points[0]))
            case .addCurveToPoint:
                path.addCurve(to: bend(e.points[2]), control1: bend(e.points[0]), control2: bend(e.points[1]))
            case .closeSubpath: path.closeSubpath()
            @unknown default: break
            }
        }
        return path
    }
}

enum ReefFriendPaint {
    case solid(UInt32)
    case vertical(UInt32, UInt32)
}

struct ReefFriendJoint {
    enum Kind { case head, nearFin, farFin, backFin, tail, dorsal }
    let kind: Kind
    let anchor: CGPoint
}

struct ReefFriendLayer {
    let name: String
    let path: Path
    let fill: ReefFriendPaint?
    let stroke: UInt32?
    let width: Double
    let joint: ReefFriendJoint?
    let clip: Path?

    init(name: String, operations: String, coordinates: [Double], fill: ReefFriendPaint?,
         stroke: UInt32?, width: Double, mirrored: Bool = false, joint: ReefFriendJoint? = nil,
         clipOperations: String? = nil, clipCoordinates: [Double] = []) {
        self.name = name; self.fill = fill; self.stroke = stroke; self.width = width
        self.joint = joint
        func contour(_ operations: String, _ coordinates: [Double]) -> Path {
            var offset = 0
            func point() -> CGPoint {
                defer { offset += 2 }
                return CGPoint(x: coordinates[offset], y: coordinates[offset + 1])
            }
            var path = Path()
            for command in operations.utf8 {
                switch command {
                case 77: path.move(to: point())
                case 76: path.addLine(to: point())
                case 67:
                    let a = point(), b = point(), end = point()
                    path.addCurve(to: end, control1: a, control2: b)
                case 81:
                    let control = point(), end = point()
                    path.addQuadCurve(to: end, control: control)
                case 90: path.closeSubpath()
                case 69:
                    let center = point(), radius = point()
                    path.addEllipse(in: CGRect(x: center.x - radius.x, y: center.y - radius.y,
                                               width: radius.x * 2, height: radius.y * 2))
                default: preconditionFailure("Unsupported generated friend path command")
                }
            }
            return mirrored ? path.applying(CGAffineTransform(a: -1, b: 0, c: 0, d: 1, tx: 300, ty: 0)) : path
        }
        self.path = contour(operations, coordinates)
        self.clip = clipOperations.map { contour($0, clipCoordinates) }
    }
}
