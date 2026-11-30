import AppKit
import SwiftUI
import ImageIO
import UniformTypeIdentifiers

// Render the actual guest movement model with an independently scripted player.
// No game launches, gameplay state or saves are involved in this visual review.
@main struct RenderHouseGuestSwim {
    @MainActor static func main() {
        let output = URL(fileURLWithPath: CommandLine.arguments[1])
        let frames = 480, step = 0.05
        let gif = CGImageDestinationCreateWithURL(output as CFURL, UTType.gif.identifier as CFString, frames, nil)!
        CGImageDestinationSetProperties(gif, [kCGImagePropertyGIFDictionary:
            [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        var guest = ReefGuestSwim(seed: 0xBA11E)
        guest.resume(at: 0)
        var wake = 0.0
        for frame in 0..<frames {
            let seconds = Double(frame) * step
            if seconds >= wake {
                wake = seconds + guest.advance(at: seconds)
                let p = guest.pose(at: seconds)
                print(String(format: "%.2fs: next wake %.2f, facing %.0f, at %.3f, %.3f", seconds, wake, p.facing, p.position.x, p.position.y))
            }
            let p = guest.pose(at: seconds)
            let renderer = ImageRenderer(content: preview(time: seconds * 1000, guest: p))
            let image = renderer.cgImage!
            CGImageDestinationAddImage(gif, image, [kCGImagePropertyGIFDictionary:
                [kCGImagePropertyGIFDelayTime: step]] as CFDictionary)
            if [0, 80, 160, 240, 320, 400].contains(frame) {
                let url = output.deletingPathExtension().appendingPathExtension("\(frame).png")
                let png = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil)!
                CGImageDestinationAddImage(png, image, nil)
                CGImageDestinationFinalize(png)
            }
        }
        CGImageDestinationFinalize(gif)
        let atPause = guest.pose(at: 24)
        guest.settle(at: 24)
        let held = guest.pose(at: 84)
        guest.resume(at: 84)
        let resumed = guest.pose(at: 84)
        print("Pause holds position:", atPause.position == held.position,
              "and facing:", atPause.facing == held.facing,
              "resume starts in place:", held.position == resumed.position)
        print(output.path)
    }

    @MainActor static func preview(time: Double, guest: ReefGuestSwim.Pose) -> some View {
        Canvas { c, _ in
            c.fill(Path(CGRect(x: 0, y: 0, width: 760, height: 500)), with: .color(PipRenderer.color(0xE3F4E7)))
            let ink = PipRenderer.color(0x164C50)
            c.draw(Text("Independent house swimming").font(.system(size: 20, weight: .medium)).foregroundColor(ink),
                   at: CGPoint(x: 380, y: 34))
            // Room coordinates use the same 1000 × 820 proportions as HouseCamera.
            func screen(_ point: CGPoint) -> CGPoint { CGPoint(x: 80 + point.x * 600, y: -30 + point.y * 492) }
            let seconds = time / 1000
            let travel = min(1, max(0, (seconds - 5) / 2.5))
            let returning = min(1, max(0, (seconds - 12) / 2.5))
            func ease(_ t: Double) -> Double { t * t * (3 - 2 * t) }
            let player = CGPoint(x: 0.27 + 0.46 * ease(travel) - 0.28 * ease(returning), y: 0.71)
            let facing = seconds < 12 ? 1.0 : -1.0
            let pos = screen(player)
            var puff = c
            puff.translateBy(x: pos.x, y: pos.y)
            puff.scaleBy(x: facing, y: 1)
            puff.translateBy(x: -57, y: -48)
            PipRenderer.drawPose(in: puff, size: CGSize(width: 114, height: 96), time: time, inflation: 0, joy: 1)
            c.draw(Text("PuffPuff").font(.system(size: 13)).foregroundColor(ink), at: CGPoint(x: pos.x, y: pos.y + 45))
            let spot = screen(guest.position), width = 76.8
            let bounds = ReefFriendCharacter.bailey.bounds(for: .threeQuarter)
            let height = width * bounds.height / bounds.width
            var friend = c
            friend.translateBy(x: spot.x - width / 2, y: spot.y - height / 2)
            ReefFriendRenderer.draw(in: friend, size: CGSize(width: width, height: height), character: .bailey,
                                    time: time, seed: 1, heading: guest.heading, effort: guest.effort,
                                    outlineReferenceWidth: 114, facing: guest.facing)
            c.draw(Text("Bailey").font(.system(size: 13)).foregroundColor(ink), at: CGPoint(x: spot.x, y: spot.y + 38))
        }.frame(width: 760, height: 500)
    }
}
