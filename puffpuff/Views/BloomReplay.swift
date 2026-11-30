import SwiftUI

/// A disposable replay of the just-completed level. This view never owns a store.
struct BloomFreeReplay: View {
    let original: CoralPuzzle
    let canAdvance: Bool
    var onClose: () -> Void
    var onNext: () -> Void
    @State private var puzzle: CoralPuzzle
    @State private var hint: Int?
    @State private var hintCover: Int?
    @State private var movingCover = false
    @State private var showMoves = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(puzzle: CoralPuzzle, canAdvance: Bool, onClose: @escaping () -> Void, onNext: @escaping () -> Void) {
        original = puzzle; self.canAdvance = canAdvance; self.onClose = onClose; self.onNext = onNext
        _puzzle = State(initialValue: puzzle.freePractice())
    }

    var body: some View {
        OceanScene(paused: showMoves) {
            VStack(spacing: 12) {
                HStack {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Replay · \(puzzle.level)").reefFont(size: 24, weight: .semibold)
                        Text("Just for fun").reefFont(size: 14)
                    }
                    Spacer()
                    PipView(happy: puzzle.isComplete).frame(width: 60, height: 50)
                    Button("Done", action: onClose).buttonStyle(ReefButtonStyle(kind: .quiet))
                }.padding(.horizontal, 22)
                ScrollView {
                    VStack(spacing: 14) {
                        BloomTapsBadge(remaining: puzzle.tapsRemaining, complete: puzzle.isComplete, bonus: false)
                        if puzzle.hasCover && !puzzle.isComplete {
                            BloomCoverControl(selecting: $movingCover, enabled: !puzzle.isOutOfTaps)
                        }
                        BloomReviewBoard(puzzle: puzzle, focus: hintCover == nil ? hint : nil,
                                         coverFocus: hintCover, movingCover: movingCover) { index in
                            if movingCover {
                                if puzzle.moveCover(to: index) {
                                    if hintCover != index { hint = nil }
                                    hintCover = nil; movingCover = false
                                }
                                return
                            }
                            guard puzzle.canTap(index) else { return }
                            withAnimation(reduceMotion ? nil : ReefMotion.response) {
                                puzzle.playTap(at: index); hint = nil; hintCover = nil
                            }
                        }
                        if puzzle.isComplete {
                            Text("\(puzzle.moves) taps").reefFont(size: 16)
                            Button("Watch your moves") { showMoves = true }
                                .buttonStyle(ReefButtonStyle(kind: .quiet))
                        } else if puzzle.isOutOfTaps {
                            Text("Try again").reefFont(size: 20, weight: .semibold)
                        } else {
                            Button("Hint") {
                                let actions = puzzle.solutionActions() ?? []
                                hint = actions.first(where: { $0.kind == .tap })?.index
                                hintCover = actions.first?.kind == .cover ? actions.first?.index : nil
                                movingCover = hintCover != nil
                            }
                                .buttonStyle(ReefButtonStyle(kind: .quiet))
                        }
                    }.padding(.horizontal, 22).padding(.bottom, 14).frame(maxWidth: .infinity)
                }.scrollIndicators(.visible)
                VStack(spacing: 6) {
                    Button(puzzle.isComplete ? "Replay again" : "Restart") {
                        puzzle = original.freePractice(); hint = nil; hintCover = nil; movingCover = false
                    }.buttonStyle(ReefButtonStyle(kind: .quiet))
                    if canAdvance {
                        Button("Next patch", action: onNext).buttonStyle(ReefButtonStyle(filled: true))
                    }
                }.padding(.horizontal, 22).padding(.bottom, 14)
            }.padding(.top, 16).foregroundStyle(ReefTheme.ink)
        }
        .sheet(isPresented: $showMoves) {
            BloomMoveShow(puzzle: puzzle) { showMoves = false }
                .environment(\.reefPaused, false)
                .presentationDetents([.large]).presentationBackground(.clear)
        }
        .frame(minWidth: 320, idealHeight: 650)
    }
}

/// Read-only viewing of recorded actions, never a solution generated after the fact.
struct BloomMoveShow: View {
    let original: CoralPuzzle
    let frames: [BloomMoveFrame]
    var onClose: () -> Void
    @AppStorage("puffpuff.bloomPlaybackSpeed") private var playbackSpeed = 0.5
    @State private var playbackID = 0
    @State private var paused = false
    @State private var manualStep = 0
    @State private var pausedAtMatch = false
    @State private var matchHoldStep: Int?
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    init(puzzle: CoralPuzzle, onClose: @escaping () -> Void) {
        original = puzzle; frames = puzzle.recordedFrames ?? []; self.onClose = onClose
    }
    private var timing: BloomPlaybackTiming { .init(moveCount: frames.count - 1, speed: playbackSpeed) }

    var body: some View {
        OceanScene(paused: paused) {
            BloomMoveClock(timing: timing, paused: paused) { phase in
                let step = reduceMotion ? manualStep : (matchHoldStep ?? min(max(0, frames.count - 1), max(0, Int(phase))))
                VStack(spacing: 14) {
                    Text("Watch your moves").reefFont(size: 25, weight: .semibold)
                        .multilineTextAlignment(.center).padding(.horizontal, 22)
                    ScrollView {
                        if frames.indices.contains(step) {
                            let frame = frames[step]
                            let board = board(at: frame)
                            VStack(spacing: 16) {
                                PipView(happy: board.isComplete).frame(width: 60, height: 48)
                                Text("\(frame.taps) / \(original.moves)").monospacedDigit().reefFont(size: 18)
                                    .accessibilityLabel("\(frame.taps) of \(original.moves) taps")
                                BloomReviewBoard(puzzle: board, focus: frame.move?.index, compact: true,
                                    frame: frame, pulse: reduceMotion ? 1 : min(1, max(0, phase - Double(step))))
                            }.padding(.horizontal, 22).padding(.bottom, 20).frame(maxWidth: .infinity)
                                .onChange(of: step) { oldStep, newStep in
                                    if original.usesMiniPattern && !pausedAtMatch,
                                       let match = frames.firstIndex(where: { $0.miniStep == 1 }),
                                       oldStep < match && newStep >= match {
                                        pausedAtMatch = true
                                        if !reduceMotion { matchHoldStep = match; paused = true }
                                    }
                                }
                        }
                    }.scrollIndicators(.visible)
                    if !reduceMotion {
                        HStack(spacing: 12) {
                            Text("Slow").reefFont(size: 14)
                            Slider(value: Binding(get: { timing.speed }, set: { playbackSpeed = $0 }), in: 0...1)
                                .tint(ReefTheme.ink)
                                .accessibilityLabel("Playback speed")
                                .accessibilityValue(timing.speed < 0.05 ? "Slowest" : timing.speed > 0.95 ? "Fastest" : "\(Int(timing.speed * 100)) percent")
                                .accessibilityHint("Adjusts speed without restarting the move show.")
                            Text("Fast").reefFont(size: 14)
                        }.padding(.horizontal, 26)
                    }
                    if paused && matchHoldStep != nil && original.usesMiniPattern {
                        Text("The pattern matched here. Play to watch the reef finish.")
                            .reefFont(size: 13).multilineTextAlignment(.center).padding(.horizontal, 22)
                    }
                    HStack(spacing: 8) {
                        if reduceMotion && manualStep < frames.count - 1 {
                            Button("Next move") { manualStep += 1 }.buttonStyle(ReefButtonStyle(kind: .quiet))
                        } else if phase < timing.finalPhase && !reduceMotion {
                            Button(paused ? "Play" : "Pause") { matchHoldStep = nil; paused.toggle() }.buttonStyle(ReefButtonStyle(kind: .quiet))
                        } else {
                            Button("Again") { manualStep = 0; paused = false; pausedAtMatch = false; matchHoldStep = nil; playbackID += 1 }
                                .buttonStyle(ReefButtonStyle(kind: .quiet))
                        }
                        Button("Done", action: onClose).buttonStyle(ReefButtonStyle(filled: true))
                    }.padding(.horizontal, 22).padding(.bottom, 16)
                }.padding(.top, 22).foregroundStyle(ReefTheme.ink)
            }.id(playbackID)
        }.frame(minWidth: 320, idealHeight: 650)
    }

    private func board(at frame: BloomMoveFrame) -> CoralPuzzle {
        var board = original
        board.cells = frame.cells; board.lighterCorals = frame.held; board.moves = frame.taps
        board.miniCells = frame.miniCells ?? board.miniCells
        board.miniStep = frame.miniStep ?? board.miniStep
        board.openedBuds = frame.openedBuds
        board.coverCoral = frame.coverCoral
        return board
    }
}

/// The move show's variable clock follows the existing pause/visibility rules.
/// Rate edits retain the exact phase; only Again starts a new clock identity.
private struct BloomMoveClock<Content: View>: View {
    let timing: BloomPlaybackTiming
    var paused: Bool
    @ViewBuilder var content: (Double) -> Content
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.reefPaused) private var reefPaused
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var appeared = false
    @State private var finished = false
    @State private var cursor: BloomPlaybackCursor

    init(timing: BloomPlaybackTiming, paused: Bool, @ViewBuilder content: @escaping (Double) -> Content) {
        self.timing = timing; self.paused = paused; self.content = content
        _cursor = State(initialValue: .init(timing: timing))
    }
    private struct Request: Equatable { let timing: BloomPlaybackTiming; let running: Bool }
    private var running: Bool { appeared && !paused && !reefPaused && !reduceMotion && scenePhase == .active && !finished }
    private var request: Request { .init(timing: timing, running: running) }
    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 30, paused: !running)) { context in
            content(cursor.phase(at: context.date))
        }
        .onAppear { appeared = true }
        .onDisappear { appeared = false }
        .task(id: request) {
            cursor.update(timing: timing, running: running, at: Date())
            guard running else { return }
            do {
                try await Task.sleep(for: .milliseconds(cursor.remaining(at: Date())))
                guard !Task.isCancelled else { return }
                finished = true
            } catch { /* A speed, scene or pause change replaces this completion task. */ }
        }
    }
}

/// A read-only glimpse aligned with the live board, over a haze of the game.
struct BloomFutureTellerOverlay: View {
    let target: CoralPuzzle
    let finalTap: Int
    let boardFrame: CGRect
    let viewport: CGSize
    var onClose: () -> Void
    @ScaledMetric(relativeTo: .body) private var captionRoom = 48.0

    private var previewFrame: CGRect {
        let availableHeight = max(100, viewport.height - captionRoom * 2 - 90)
        let side = min(boardFrame.width, viewport.width - 44, availableHeight)
        let minY = captionRoom + 14
        let maxY = max(minY, viewport.height - side - captionRoom - 76)
        return CGRect(x: (viewport.width - side) / 2,
                      y: min(maxY, max(minY, boardFrame.minY)), width: side, height: side)
    }

    var body: some View {
        let frame = previewFrame
        ZStack {
            Rectangle().fill(ReefTheme.glass.opacity(0.48))
                .ignoresSafeArea()
                .contentShape(Rectangle())
                .onTapGesture(perform: onClose)
                .accessibilityHidden(true)
            ReefIconLabel("Aim for this", .futureTeller, size: 30)
                .reefFont(size: 19, weight: .semibold)
                .multilineTextAlignment(.center)
                .frame(width: viewport.width - 44, height: captionRoom)
                .position(x: viewport.width / 2, y: frame.minY - captionRoom / 2 - 4)
            BloomReviewBoard(puzzle: target, focus: finalTap, showsMiniBoard: false)
                .frame(width: frame.width, height: frame.height)
                .position(x: frame.midX, y: frame.midY)
                .accessibilityLabel("Future Teller. Possible final board. Winning tap: row \(finalTap / target.size + 1), column \(finalTap % target.size + 1).")
            Text(target.hasBuds && target.budsOpen ? "With every bud open, tap the gold ring." : target.hasCover ? "Match the cover position, then tap the gold ring." : target.usesMiniPattern ? "With the mini pattern matched, tap the gold ring." : "Then tap the gold ring.").reefFont(size: 16)
                .multilineTextAlignment(.center)
                .frame(width: viewport.width - 44, height: captionRoom)
                .position(x: viewport.width / 2, y: frame.maxY + captionRoom / 2 + 4)
        }
        .overlay(alignment: .bottom) {
            Button("Keep playing", action: onClose)
                .buttonStyle(ReefButtonStyle(filled: true))
                .padding(.horizontal, 22).padding(.bottom, 16)
        }
        .foregroundStyle(ReefTheme.ink)
    }
}

struct BloomReviewBoard: View {
    let puzzle: CoralPuzzle
    var focus: Int?
    var coverFocus: Int? = nil
    var movingCover = false
    var compact = false
    var showsMiniBoard = true
    var frame: BloomMoveFrame?
    var pulse = 0.0
    var onTap: ((Int) -> Void)? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        VStack(spacing: 12) {
            if showsMiniBoard && puzzle.hasMiniBoard { BloomMiniBoard(puzzle: puzzle) }
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: 8), count: puzzle.size), spacing: 8) {
                ForEach(puzzle.cells.indices, id: \.self) { i in
                    if puzzle.isGap(i) {
                        Color.clear.aspectRatio(1, contentMode: .fit).accessibilityHidden(true)
                    } else {
                        CoralCell(lit: puzzle.cells[i], stone: puzzle.stones.contains(i),
                            current: puzzle.currents.contains(i), vertical: puzzle.isVertical(i), star: puzzle.stars.contains(i),
                            wholeRow: puzzle.isRowCoral(i), wholeColumn: puzzle.isColumnCoral(i), burst: puzzle.isBurst(i), hint: focus == i,
                            seed: Double(i), species: CoralSpecies(rawValue: (i + i / puzzle.size) % 3) ?? .peachSprig,
                            linkedGroupID: puzzle.linkedGroupID(at:i), covered: puzzle.isCovered(i), bloom: puzzle.isComplete ? 1 : 0,
                            swell: reduceMotion ? 0 : (frame?.affected.contains(i) == true ? sin(.pi * pulse) * 0.6 : 0)) { onTap?(i) }
                            .allowsHitTesting(onTap != nil && (movingCover ? puzzle.canMoveCover(to: i) : puzzle.canTap(i)))
                            .overlay {
                                CoralSpecialMarks(caged: puzzle.isCaged(i), miniColor: puzzle.miniColorID(at:i), bud: puzzle.isBud(i), open: puzzle.isBudOpen(i))
                                if coverFocus == i { BloomCoverTarget() }
                            }
                            .accessibilityLabel(tileLabel(i))
                            .animation(reduceMotion ? nil : .easeOut(duration: 0.16), value: puzzle.cells[i])
                    }
                }
            }.padding(12).frame(maxWidth: puzzle.size == 1 ? 126 : puzzle.size == 2 ? 228 : compact ? 280 : puzzle.size > 5 ? 360 : 320)
                .background(BloomReefBed(size: puzzle.size, gaps: puzzle.gaps ?? [], complete: puzzle.isComplete))
                .overlay {
                    if let frame, let move = frame.move, move.kind != .cover, !reduceMotion, pulse < 1 {
                        BloomMoveGleam(size: puzzle.size, origin: move.index, targets: frame.affected, phase: pulse)
                    }
                }
        }
    }

    private func tileLabel(_ index: Int) -> String {
        let kind: String
        if puzzle.stones.contains(index) { kind = "pebble" }
        else if puzzle.isCaged(index) { kind = "caged coral" }
        else if let groupID = puzzle.linkedGroupID(at:index) {
            kind = "\(BloomLinkedPalette.name(groupID)) linked coral, group of \(puzzle.linkedGroup(at:index).count)"
        }
        else if puzzle.isBud(index) { kind = puzzle.budDescription(at: index) + (puzzle.cells[index] ? "Glowing." : "Sleepy.") }
        else if let color = puzzle.miniColorID(at: index) { kind = "\(BloomMiniColor.name(color)) mini-board coral \(color + 1)" }
        else { kind = puzzle.cells[index] ? "glowing coral" : "sleepy coral" }
        return "Row \(index / puzzle.size + 1), column \(index % puzzle.size + 1), \(kind)\(puzzle.isCovered(index) ? ", protected by the movable cover" : "")\(coverFocus == index ? ", move the cover here" : "")"
    }
}

struct BloomCoverControl: View {
    @Binding var selecting: Bool
    var enabled = true
    var body: some View {
        VStack(spacing: 4) {
            Button { selecting.toggle() } label: {
                HStack(spacing: 8) {
                    Image("MovableCover").resizable().scaledToFit().frame(width: 30, height: 30)
                    Text(selecting ? "Cancel" : "Move cover").reefFont(size: 16)
                }
            }.buttonStyle(ReefButtonStyle(kind: .quiet)).disabled(!enabled)
                .accessibilityHint("Choose a new coral for the cover. Moving it is free.")
            if selecting { Text("Tap a coral to move the cover.").reefFont(size: 14).multilineTextAlignment(.center) }
        }
    }
}

struct BloomCoverTarget: View {
    var body: some View {
        Text("×").font(.system(size: 23, weight: .bold))
            .foregroundStyle(ReefTheme.hintCore).frame(width: 32, height: 32)
            .background(Circle().fill(ReefTheme.ink))
            .overlay(Circle().stroke(ReefTheme.hintGold, lineWidth: 2))
            .allowsHitTesting(false).accessibilityHidden(true)
    }
}

/// An isolated, skippable teaching board; no store, rewards or supplies.
struct BloomCoverLesson: View {
    var onClose: () -> Void
    @State private var puzzle = CoralPuzzle.make(level: 201).freePractice()
    @State private var moving = false
    private var next: BloomMove? { puzzle.solutionActions()?.first }
    var body: some View {
        OceanScene {
            ScrollView {
                VStack(spacing: 16) {
                    Text("Movable cover").reefFont(size: 28, weight: .semibold)
                    Text("The coral underneath stays lit or unlit, even when a ripple reaches it. Move the cover for free to light the whole reef.")
                        .reefFont(size: 16).multilineTextAlignment(.center)
                    if !puzzle.isComplete { BloomCoverControl(selecting: $moving) }
                    BloomReviewBoard(puzzle: puzzle, focus: next?.kind == .tap ? next?.index : nil,
                                     coverFocus: next?.kind == .cover ? next?.index : nil, movingCover: moving) { index in
                        if moving {
                            if puzzle.moveCover(to: index) { moving = false }
                        } else { _ = puzzle.playTap(at: index) }
                    }
                    if !puzzle.isComplete {
                        Text(next?.kind == .cover ? "Choose Move cover, then tap the ×." : "Try the gold ring.")
                            .reefFont(size: 15).multilineTextAlignment(.center)
                    }
                    Button(puzzle.isComplete ? "Play" : "Skip", action: onClose).buttonStyle(ReefButtonStyle(filled: true))
                }.padding(24).frame(maxWidth: 390).frame(maxWidth: .infinity).foregroundStyle(ReefTheme.ink)
            }
        }.frame(minWidth: 330, minHeight: 560)
    }
}

/// Little pearls of light trace the real ripple from the tapped coral to its targets.
private struct BloomMoveGleam: View {
    let size: Int
    let origin: Int
    let targets: [Int]
    let phase: Double
    var body: some View {
        Canvas { context, bounds in
            let side = (bounds.width - 24 - CGFloat(size - 1) * 8) / CGFloat(size)
            func center(_ i: Int) -> CGPoint {
                CGPoint(x: 12 + CGFloat(i % size) * (side + 8) + side / 2,
                        y: 12 + CGFloat(i / size) * (side + 8) + side / 2)
            }
            let start = center(origin)
            let travel = ReefMotion.segment(phase, from: 0, to: 1)
            for target in targets {
                let end = center(target)
                let point = CGPoint(x: start.x + (end.x - start.x) * travel, y: start.y + (end.y - start.y) * travel)
                let radius = 2 + 3 * sin(.pi * phase)
                var glow = context
                glow.addFilter(.shadow(color: ReefTheme.gold.opacity(0.8), radius: 7))
                glow.fill(Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2)),
                          with: .color(ReefTheme.hintCore.opacity(1 - phase * 0.5)))
            }
            let r = side * (0.15 + phase * 0.48)
            context.stroke(Path(ellipseIn: CGRect(x: start.x - r, y: start.y - r, width: r * 2, height: r * 2)),
                           with: .color(ReefTheme.gold.opacity(1 - phase)), lineWidth: 2)
        }.allowsHitTesting(false).accessibilityHidden(true)
    }
}

struct BloomStrategyLibrary: View {
    let school: ReefCove.School
    let progress: FirstReefProgress
    var onClose: () -> Void
    @State private var selected: BloomStrategy?
    @AppStorage("puffpuff.strategy.finished") private var finished = ""
    var body: some View {
        OceanScene {
            VStack(spacing: 14) {
                HStack {
                    Text(school.title).reefFont(size: 25, weight: .semibold)
                    Spacer()
                    Button("Leave", action: onClose).buttonStyle(ReefButtonStyle(kind: .quiet))
                }.padding(.horizontal, 22)
                Text("Free lessons. Learn a strategy, then try it yourself.")
                    .reefFont(size: 14).multilineTextAlignment(.center).padding(.horizontal, 22)
                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(BloomStrategy.allCases.filter { $0.schoolWorld == school.world }) { lesson in
                            let unlocked = lesson.isUnlocked(in: progress)
                            Button { selected = lesson } label: {
                                HStack(spacing: 12) {
                                    Image(systemName: unlocked ? "book" : "lock")
                                    VStack(alignment: .leading, spacing: 4) {
                                        Text(lesson.title).reefFont(size: 17, weight: .semibold)
                                        Text(finished.split(separator: ",").contains(Substring(lesson.rawValue)) ? "Practiced · play again" : "Try this lesson")
                                            .reefFont(size: 13)
                                    }
                                    Spacer(minLength: 0)
                                }.multilineTextAlignment(.leading).padding(6)
                            }.buttonStyle(ReefButtonStyle(kind: .quiet)).disabled(!unlocked)
                        }
                    }.padding(.horizontal, 22).padding(.bottom, 20)
                }
            }.padding(.top, 20).foregroundStyle(ReefTheme.ink)
        }
        .sheet(item: $selected) { lesson in
            BloomStrategyLesson(lesson: lesson) { selected = nil }
                .environment(\.reefPaused, false).presentationDetents([.large]).presentationBackground(.clear)
        }
    }
}

struct BloomStrategyLesson: View {
    let lesson: BloomStrategy
    var onClose: () -> Void
    @State private var challenge = false
    @State private var teachingStep = 0
    @State private var practiceVariation = 0
    private let steps: [BloomTeachingStep]
    @State private var puzzle: CoralPuzzle
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @AppStorage("puffpuff.strategy.finished") private var finished = ""
    init(lesson: BloomStrategy, onClose: @escaping () -> Void) {
        self.lesson = lesson; self.onClose = onClose
        steps = lesson.teachingSteps()
        _puzzle = State(initialValue: lesson.puzzle(challenge: false))
    }
    private var guide: Int? { lesson == .buds || challenge || puzzle.isComplete || !steps.indices.contains(teachingStep) ? nil : steps[teachingStep].tap }
    var body: some View {
        OceanScene {
            VStack(spacing: 12) {
                HStack {
                    Text(lesson.title).reefFont(size: 23, weight: .semibold)
                    Spacer(minLength: 6)
                    Button("Done", action: onClose).buttonStyle(ReefButtonStyle(kind: .quiet))
                }.padding(.horizontal, 22)
                ScrollView {
                    VStack(spacing: 14) {
                        Text(challenge ? "Your turn" : "Try an example").reefFont(size: 17, weight: .semibold)
                        Text(lesson.advice).reefFont(size: 15).multilineTextAlignment(.center)
                        BloomReviewBoard(puzzle: puzzle, focus: guide) { index in
                            guard puzzle.canTap(index), lesson == .buds || challenge || index == guide else { return }
                            withAnimation(reduceMotion ? nil : ReefMotion.response) {
                                if puzzle.playTap(at: index) && !challenge { teachingStep += 1 }
                            }
                        }
                        if lesson == .buds {
                            Text("Opening a bud stays saved. That tap cannot be undone or refunded.")
                                .reefFont(size: 13).multilineTextAlignment(.center)
                        }
                        if lesson.hasBottomGuide { BloomBottomPatternGuide(size: puzzle.size) }
                        if puzzle.isComplete {
                            Text(challenge || lesson == .buds ? "You worked it out!" : "Now try without the guide.").reefFont(size: 17, weight: .semibold)
                        } else if !challenge && lesson != .buds {
                            Text(steps.indices.contains(teachingStep) ? steps[teachingStep].text : lesson.advice)
                                .reefFont(size: 14).multilineTextAlignment(.center)
                        }
                    }.padding(.horizontal, 22).padding(.bottom, 12).frame(maxWidth: .infinity)
                }
                HStack(spacing: 8) {
                    Button("Start over") { puzzle = lesson.puzzle(challenge: challenge, variation: practiceVariation); teachingStep = 0 }
                        .buttonStyle(ReefButtonStyle(kind: .quiet))
                    if !challenge {
                        Button("Try it yourself") { challenge = true; puzzle = lesson.puzzle(challenge: true) }
                            .buttonStyle(ReefButtonStyle(filled: true))
                    } else if puzzle.isComplete {
                        if lesson.hasBottomGuide {
                            Button("Another") {
                                practiceVariation += 1
                                puzzle = lesson.puzzle(challenge: true, variation: practiceVariation)
                            }.buttonStyle(ReefButtonStyle(kind: .quiet))
                                .accessibilityLabel("Try another bottom-row pattern")
                        }
                        Button("Done", action: onClose).buttonStyle(ReefButtonStyle(filled: true))
                    }
                }.padding(.horizontal, 22).padding(.bottom, 16)
            }.padding(.top, 16).foregroundStyle(ReefTheme.ink)
        }
        .onChange(of: puzzle.isComplete) { _, complete in
            if challenge && complete {
                var done = Set(finished.split(separator: ",").map(String.init)); done.insert(lesson.rawValue)
                finished = done.sorted().joined(separator: ",")
            }
        }
    }
}

/// Free bud reefs use the same production rules as the campaign.
struct BloomPatternPlayground: View {
    @Environment(\.dismiss) private var dismiss
    @State private var level = 150
    @State private var puzzle = CoralPuzzle.make(level: 150).freePractice()
    var body: some View {
        OceanScene {
            VStack(spacing: 14) {
                HStack {
                    Text("Bud coral").reefFont(size: 24, weight: .semibold)
                    Spacer()
                    Button("Done") { dismiss() }.buttonStyle(ReefButtonStyle(kind: .quiet))
                }
                Picker("Reef", selection: $level) {
                    Text("First bud").tag(150)
                    Text("With pebbles").tag(155)
                }.pickerStyle(.segmented)
                ScrollView {
                    BloomReviewBoard(puzzle: puzzle) { _ = puzzle.playTap(at: $0) }
                        .frame(maxWidth: .infinity)
                    if puzzle.isComplete { Text("Every bud open · reef glowing").reefFont(size: 18, weight: .semibold) }
                }
                Button("Start over") { puzzle = CoralPuzzle.make(level: level).freePractice() }
                    .buttonStyle(ReefButtonStyle(kind: .quiet))
            }.padding(22).foregroundStyle(ReefTheme.ink)
        }.onChange(of: level) { _, value in puzzle = CoralPuzzle.make(level: value).freePractice() }
    }
}


struct BloomBottomPatternGuide: View {
    let size: Int
    @State private var expanded = false
    var body: some View {
        DisclosureGroup("Bottom-row guide · \(size)×\(size)", isExpanded: $expanded) {
            VStack(alignment: .leading, spacing: 10) {
                Text("Match the ON/OFF lights along the bottom. Tap the listed columns in the top row, then work down again.")
                    .reefFont(size: 13).fixedSize(horizontal: false, vertical: true)
                ForEach(BloomRowChase.endings(size: size)) { ending in
                    HStack(spacing: 12) {
                        HStack(spacing: 4) {
                            ForEach(0..<size, id: \.self) { col in
                                let off = ending.darkMask & (1 << col) != 0
                                VStack(spacing: 2) {
                                    Circle().fill(off ? ReefTheme.abyss : ReefTheme.hintCore)
                                        .overlay(Circle().strokeBorder(ReefTheme.ink.opacity(0.5), lineWidth: 1))
                                        .frame(width: 18, height: 18)
                                    Text(off ? "OFF" : "ON").reefFont(size: 7, weight: .bold)
                                }
                            }
                        }.accessibilityElement(children: .ignore)
                            .accessibilityLabel("Bottom row: " + (0..<size).map { ending.darkMask & (1 << $0) != 0 ? "off" : "on" }.joined(separator: ", "))
                        Spacer(minLength: 0)
                        Text("Top: " + ending.topColumns.map { String($0 + 1) }.joined(separator: ", "))
                            .reefFont(size: 13, weight: .semibold)
                    }
                }
                Text("Count columns from the left. Plain square reefs only.").reefFont(size: 12)
            }.padding(.top, 8)
        }.reefFont(size: 15, weight: .semibold).tint(ReefTheme.ink)
            .padding(12).background(ReefTheme.glass.opacity(0.7), in: RoundedRectangle(cornerRadius: 16))
    }
}
