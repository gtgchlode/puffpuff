import AppKit
import SwiftUI
import ImageIO
import UniformTypeIdentifiers

// Standalone visual review. Compile with ReefFriendArtwork/Paths and
// PipView/Paths/ReefMotion; it never launches the game or touches a save.
@main struct RenderReefFriends {
    @MainActor static func main() throws {
        let output = URL(fileURLWithPath: CommandLine.arguments[1])
        let pose: ReefFriendPose = CommandLine.arguments.contains("--front") ? .front : .threeQuarter
        let frames = 160
        guard let gif = CGImageDestinationCreateWithURL(output as CFURL, UTType.gif.identifier as CFString,
                                                        frames, nil) else { fatalError("Cannot create preview") }
        CGImageDestinationSetProperties(gif, [kCGImagePropertyGIFDictionary:
            [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        for frame in 0..<frames {
            let time = Double(frame) * 50
            let renderer = ImageRenderer(content: preview(time: time, pose: pose))
            renderer.scale = 1
            guard let image = renderer.cgImage else { fatalError("Cannot render frame") }
            CGImageDestinationAddImage(gif, image, [kCGImagePropertyGIFDictionary:
                [kCGImagePropertyGIFDelayTime: 0.05]] as CFDictionary)
            if [0, 15, 40, 60, 100, 140].contains(frame) {
                let file = output.deletingPathExtension().appendingPathExtension("\(frame).png")
                let png = CGImageDestinationCreateWithURL(file as CFURL, UTType.png.identifier as CFString, 1, nil)!
                CGImageDestinationAddImage(png, image, nil)
                CGImageDestinationFinalize(png)
            }
        }
        guard CGImageDestinationFinalize(gif) else { fatalError("Cannot finish preview") }
        print(output.path)
    }

    @MainActor static func preview(time: Double, pose: ReefFriendPose) -> some View {
        Canvas { context, _ in
            context.fill(Path(CGRect(x: 0, y: 0, width: 1000, height: 350)), with: .color(PipRenderer.color(0xE3F4E7)))
            let names = ["PuffPuff", "Bailey", "Baby Turtle", "Mama Turtle", "Seabiscuit"]
            for i in 0..<5 {
                context.draw(Text(names[i]).font(.system(size: 17, weight: .medium))
                    .foregroundColor(PipRenderer.color(0x164C50)), at: CGPoint(x: 100 + i * 200, y: 28))
                var c = context
                c.translateBy(x: Double(i * 200 + 15), y: 55)
                if i == 0 {
                    PipRenderer.drawPose(in: c, size: CGSize(width: 170, height: 190), time: time, inflation: 0, joy: 1)
                } else {
                    ReefFriendRenderer.draw(in: c, size: CGSize(width: 170, height: 190),
                                            character: ReefFriendCharacter.allCases[i - 1], time: time,
                                            seed: Double(i - 1), pose: pose)
                }
            }
            // Use the same sizes/reference widths as the cove and house, so
            // ink can be compared on the actual differently-sized companions.
            for (i, label) in ["Cove · game size", "House · game size"].enumerated() {
                let x = Double(i) * 500
                context.draw(Text(label).font(.system(size: 14)).foregroundColor(PipRenderer.color(0x164C50)),
                             at: CGPoint(x: x + 120, y: 300))
                let puffWidth = i == 0 ? 88.0 : 95.0
                let friendWidth = i == 0 ? 61.44 : 64.0
                var puff = context
                puff.translateBy(x: x + 240, y: 258)
                PipRenderer.drawPose(in: puff, size: CGSize(width: puffWidth, height: puffWidth * 270 / 320),
                                     time: time, inflation: 0, joy: 1)
                var friend = context
                friend.translateBy(x: x + 355, y: 278)
                let bounds = ReefFriendCharacter.bailey.bounds(for: pose)
                ReefFriendRenderer.draw(in: friend, size: CGSize(width: friendWidth, height: friendWidth * bounds.height / bounds.width),
                                        character: .bailey, time: time, seed: 1, pose: pose,
                                        outlineReferenceWidth: puffWidth)
            }
        }.frame(width: 1000, height: 350)
    }
}
