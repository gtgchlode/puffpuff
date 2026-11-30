import Foundation

struct CoralPuzzle: Codable {
    static let levelLimit = 250
    let level: Int
    let size: Int
    var cells: [Bool]
    var moves = 0 // Every physical tap, including reversals; used by playback/pearl scores.
    var countedMoves: Int? = nil // Optional for legacy saves; the tap allowance uses this.
    var undoTap: Int? = nil // Only the immediately preceding un-reversed tap can refund.
    var undoTapRefundable: Bool? = nil // A saved goal opening cannot be refunded by reversing only the lights.
    var history: [[Bool]] = [] // Retain legacy save data; Restart replaced Undo.
    var recording: BloomRecording? = nil // Actual actions; absent on older attempts.
    var rewarded = false
    var stones: [Int] = []
    var currents: [Int] = []
    var stars: [Int] = []
    // Optional so older saved attempts keep their original tap rules.
    var verticals: [Int]? = nil
    // Repeatable line corals. The entire line reaches across gaps/pebbles,
    // changing only coral; lighter-protected targets remain on.
    var rowCorals: [Int]? = nil
    var columnCorals: [Int]? = nil
    var burstCorals: [Int]? = nil // Self plus all eight adjacent coral; introduced at 85.
    var linkedPairs: [[Int]]? = nil // Legacy key; each array is a color-coded linked group.
    var cagedCorals: [Int]? = nil // Cannot be tapped directly; ripples can still flip it.
    var budCorals: [Int]? = nil // Opens on a direct tap with all orthogonal coral neighbors lit.
    var openedBuds: [Int]? = nil // Monotonic milestones; their lights still follow ordinary ripples.
    var miniPatternMatching: Bool? = nil // Static target; nil preserves saved color-sequence attempts.
    var miniCells: [Bool]? = nil
    var miniColorCorals: [Int]? = nil // Main-board coral for colors 0...3.
    var miniPatterns: [[Int]]? = nil // Mini-board cells toggled by each color.
    var miniOrder: [Int]? = nil // Required color sequence; wrong colors still pulse Glow.
    var miniStep: Int? = nil
    var coverCoral: Int? = nil // One permanent movable cover; nil on ordinary boards.
    var revealedCover: Int? = nil // Move here before following the same paid tap hint.
    var futureTellerCoverCoral: Int? = nil // Cover position in the purchased ending.
    var pearlTarget: Int? = nil
    var specialLevel: Bool? = nil
    var isSpecialLevel: Bool { specialLevel ?? (level == 100) }
    var feature = "classic"
    // Optional for decoding saves made before the tap-budget content update.
    var tapLimit: Int? = nil
    var contentRevision: Int? = nil
    var extraTaps: Int? = nil
    // A purchased reveal belongs to this exact board, including in a replay checkpoint.
    var revealedHint: Int? = nil
    // A glimpse reveals only a possible final arrangement, never the route to it.
    var futureTellerFinalTap: Int? = nil
    var earnedFutureTeller: Bool? = nil
    var earnedHint: Bool? = nil
    var earnedHints: Int? = nil
    var earnedShot: Bool? = nil
    var earnedShots: Int? = nil
    var earnedLighter: Bool? = nil
    var earnedBouncyBlock: Bool? = nil
    var earnedCurrentAdder:Bool? = nil
    var earnedLifeGift: BloomLifeGift? = nil
    // Keep square coordinates for adjacency, but these slots are open water.
    // Optional so existing boards retain their exact original footprint.
    var gaps: [Int]? = nil
    // A lighter holds one coral on for this attempt. Projecting out that target
    // preserves solvability; its own tap can still affect neighboring coral.
    var lighterCorals: [Int]? = nil
    var unlimitedLifeAttempt: Bool? = nil
    var attemptStarted: Bool? = nil
    // One failed/abandoned attempt can never debit twice, even after more moves.
    var lifeLossHandled: Bool? = nil
    // After restarting, require at least one coral tap before restarting again.
    var restartLockedUntilMove: Bool? = nil

    func isGap(_ index: Int) -> Bool { gaps?.contains(index) == true }
    func isVertical(_ index: Int) -> Bool { verticals?.contains(index) == true }
    func isRowCoral(_ index: Int) -> Bool { rowCorals?.contains(index) == true }
    func isColumnCoral(_ index: Int) -> Bool { columnCorals?.contains(index) == true }
    func isBurst(_ index: Int) -> Bool { burstCorals?.contains(index) == true }
    func isCaged(_ index: Int) -> Bool { cagedCorals?.contains(index) == true }
    var hasCover: Bool { coverCoral != nil }
    func isCovered(_ index: Int) -> Bool { coverCoral == index }
    func canMoveCover(to index: Int) -> Bool {
        hasCover && !isComplete && tapsRemaining > 0 && isCoral(index) && !isCovered(index)
    }
    @discardableResult
    mutating func moveCover(to index: Int) -> Bool {
        guard canMoveCover(to: index) else { return false }
        record(.init(kind: .cover, index: index))
        coverCoral = index
        undoTap = nil; undoTapRefundable = nil
        if revealedCover == index { revealedCover = nil }
        else { revealedCover = nil; revealedHint = nil }
        return true
    }
    func linkedGroupID(at index: Int) -> Int? {
        (linkedPairs ?? []).firstIndex(where: { $0.contains(index) })
    }
    func linkedGroup(at index: Int) -> [Int] {
        guard let group = linkedGroupID(at: index) else { return [] }
        return (linkedPairs ?? [])[group]
    }
    func linkedPartners(of index: Int) -> [Int] { linkedGroup(at: index).filter { $0 != index } }
    func linkedPartner(of index: Int) -> Int? { linkedPartners(of: index).first }
    func isLinked(_ index: Int) -> Bool { linkedGroupID(at: index) != nil }
    var hasExpandedLinkedGroup: Bool { (linkedPairs ?? []).contains { $0.count > 2 } }
    var hasBuds: Bool { !(budCorals ?? []).isEmpty }
    func isBud(_ index: Int) -> Bool { budCorals?.contains(index) == true }
    func isBudOpen(_ index: Int) -> Bool { openedBuds?.contains(index) == true }
    func budNeighbors(at index: Int) -> [Int] {
        Self.neighbors(size: size, at: index).filter { $0 != index && isCoral($0) }
    }
    func canOpenBud(at index: Int) -> Bool {
        isBud(index) && !isBudOpen(index) && budNeighbors(at: index).allSatisfy { cells[$0] }
    }
    var budsOpen: Bool { (budCorals ?? []).allSatisfy(isBudOpen) }
    var budInstruction: String {
        "Tap a bud when the coral directly above, below, left and right are lit to open it. Its tap still sends a ripple. Open every bud and light the whole reef."
    }
    func budDescription(at index: Int) -> String {
        isBud(index) ? (isBudOpen(index) ? "Open bud. " : "Closed bud. ") : ""
    }
    func miniColorID(at index: Int) -> Int? { miniColorCorals?.firstIndex(of: index) }
    var hasMiniBoard: Bool { miniCells?.isEmpty == false }
    var usesMiniPattern: Bool { miniPatternMatching == true }
    var miniMatched: Bool { usesMiniPattern && miniStep == 1 }
    var matchesMiniTarget: Bool {
        guard usesMiniPattern, let target = miniCells, let colors = miniColorCorals,
              target.count == colors.count else { return false }
        return zip(colors, target).allSatisfy { cells[$0.0] == $0.1 }
    }
    mutating func checkMiniMatch() {
        if !miniMatched && matchesMiniTarget { miniStep = 1 }
    }
    func canLight(_ index: Int) -> Bool {
        guard isCoral(index), !isCaged(index), !isCovered(index), !cells[index] else { return false }
        if usesMiniPattern && !miniMatched, let color = miniColorID(at: index), miniCells?[color] == false { return false }
        return true
    }
    var miniInstruction: String {
        usesMiniPattern
            ? "Match the colored coral to the mini pattern, all at once. Then light the whole reef."
            : "Tap the colored coral in the shown order, then light the whole reef."
    }
    var nextMiniColor: Int? {
        let order = miniOrder ?? []
        let step = min(max(0, miniStep ?? 0), order.count)
        return step < order.count ? order[step] : nil
    }
    var hasLineCorals: Bool { !(rowCorals ?? []).isEmpty || !(columnCorals ?? []).isEmpty }
    func isCoral(_ index: Int) -> Bool { cells.indices.contains(index) && !isGap(index) && !stones.contains(index) }
    var hasGaps: Bool { !(gaps ?? []).isEmpty }
    var coralIndices: [Int] { cells.indices.filter(isCoral) }
    var isComplete: Bool {
        coralIndices.allSatisfy { cells[$0] } && budsOpen && (usesMiniPattern ? miniMatched : (miniCells?.allSatisfy { $0 } ?? true))
    }
    var baseTapLimit: Int { max(1, tapLimit ?? size * size + 18) }
    var allowedTaps: Int { baseTapLimit + max(0, extraTaps ?? 0) }
    var spentTaps: Int { countedMoves ?? moves }
    var tapsRemaining: Int { max(0, allowedTaps - spentTaps) }
    func canUndoTap(_ index: Int) -> Bool {
        !isComplete && isCoral(index) && !isCaged(index) && undoTap == index
            && !canOpenBud(at: index) && undoTapRefundable != false && spentTaps > 0 && tapsRemaining > 0
    }
    func canTap(_ index: Int) -> Bool { !isComplete && tapsRemaining > 0 && isCoral(index) && !isCaged(index) }

    @discardableResult
    mutating func playTap(at index: Int) -> Bool {
        guard canTap(index) else { return false }
        let openingBud = canOpenBud(at: index)
        let reversing = canUndoTap(index) && !openingBud, spent = spentTaps, miniStepBefore = miniStep ?? 0
        record(.init(kind: .tap, index: index))
        applyTap(at: index)
        let advancedMiniPattern = (miniStep ?? 0) > miniStepBefore
        countedMoves = spent + (reversing ? -1 : 1)
        undoTap = reversing ? nil : index
        undoTapRefundable = reversing ? nil : !(advancedMiniPattern || openingBud)
        return true
    }
    var isOutOfTaps: Bool { !isComplete && tapsRemaining == 0 }
    var isTutorial: Bool { level <= 4 }
    var awake: Int { coralIndices.filter { cells[$0] }.count }
    var coralCount: Int { coralIndices.count }
    var earnedPearl: Bool { isComplete && pearlTarget.map { moves <= $0 } == true }

    var lesson: String {
        if level <= 10 {
            return switch level {
            case 1: "Tap the sleepy coral inside the gold ring to make it glow."
            case 2: "Tap the gold-ring coral. It flips itself and its side neighbors. Diagonal coral stays as it is."
            case 3: moves == 0 ? "Tap the gold ring. Two glowing neighbors will go sleepy. That's okay — the next tap will wake them." : "Every tap flips both ways: sleepy becomes glowing, and glowing becomes sleepy. Follow the next gold ring."
            case 4: "On a bigger reef, a tap reaches up, down, left, and right. Follow the gold ring to wake all five."
            case 5: "Your turn! One corner tap can wake this whole patch. Hint can show you where."
            case 6: "Two ripples will do it. Look for sleepy coral in opposite corners."
            case 7: "Plan two taps. A glowing coral can be the right place to tap, too."
            case 8, 9: "Take your time. Wake every coral before your taps run out."
            default: "A little more room to bloom. The same neighbor rule works on this bigger reef."
            }
        }
        return switch feature {
        case "pearl": "A pearl bonus! Bloom within \(pearlTarget ?? 0) taps for 1 extra Glow."
        case "stone": "Pebbles rest here. They don't change and can't be tapped."
        case "current": "↔ coral flips itself and its left and right neighbors."
        case "vertical": "↕ coral flips itself and the coral just above and below."
        case "star": "Diagonal coral flips itself and its four diagonal neighbors."
        case "burst": "Burst coral flips itself and every coral around it."
        case "line": "Line coral flips its whole row or column, including itself. Pebbles and water stay as they are."
        case "linked": "Linked coral flips its mate once when tapped. The mate does not start another ripple."
        case "linkedGroup": "Linked coral in the same color group flips together when you tap any member. The group does not start a second ripple."
        case "cage": "Caged coral cannot be tapped directly, but ripples can flip it. It must be lit to win."
        case "bud": budInstruction
        case "mini": miniInstruction
        case "cover": "Move the cover for free. The coral underneath keeps its current state, even when a ripple reaches it. Light every coral to win."
        case "mixed": [
            stones.isEmpty ? nil : "Pebbles stay still.",
            currents.isEmpty ? nil : "Arrow coral flips itself and its left/right neighbors.",
            (verticals ?? []).isEmpty ? nil : "↕ coral flips itself and the coral just above and below.",
            stars.isEmpty ? nil : "Diagonal coral flips itself and its diagonal neighbors.",
            (burstCorals ?? []).isEmpty ? nil : "Burst coral flips itself and every coral around it.",
            hasLineCorals ? "Line coral flips its whole row or column, including itself." : nil,
            (linkedPairs ?? []).isEmpty ? nil : hasExpandedLinkedGroup
                ? "Tapping a linked coral flips every other coral in its same-color group once; group members do not ripple again."
                : "A tapped linked coral flips its mate once; the mate does not ripple again.",
            (cagedCorals ?? []).isEmpty ? nil : "Caged coral cannot be tapped directly, but ripples can flip it. It must be lit to win.",
            hasMiniBoard ? miniInstruction : nil,
            hasBuds ? budInstruction : nil,
            hasCover ? "Move the cover for free. Its coral stays lit or unlit until the cover moves." : nil
        ].compactMap { $0 }.joined(separator: " ")
        default: "Tap a coral to flip it and its up, down, left, and right neighbors."
        }
    }

    var teachingTitle: String {
        switch level {
        case 1: "One little light"
        case 2: "Meet the neighbors"
        case 3: "Light flips both ways"
        case 4: "One tap, five corals"
        case 5: "Your first solo bloom"
        case 105: "Linked coral"
        case 125: "Caged coral"
        case 150: hasBuds ? "Bud coral" : "Mini board"
        case 170: "Linked coral groups"
        case 201: "Move the cover"
        default: "Wake the whole reef"
        }
    }

    var completionMessage: String {
        switch level {
        case 1: "You made your first light!"
        case 2: "One tap reached its neighbors."
        case 3: "Sleepy can become glowing again."
        case 4: "You've learned the ripple!"
        case 100: "100 patches of lovely."
        default: "A little bloom. A big smile."
        }
    }

    var nextLessonLabel: String {
        switch level {
        case 1: "Meet the neighbors"
        case 2: "Try two ripples"
        case 3: "Try a bigger reef"
        case 4: "Try it on your own"
        default: "Next patch"
        }
    }

    static func make(level: Int) -> CoralPuzzle {
        if let packed = BloomPack.levels.first(where: { $0.level == level }) { return packed }
        let size = level <= 6 ? 3 : (level <= 20 ? 4 : 5)
        var random = ReefRandom(seed: UInt64(level) &* 7919 &+ 42)
        let count = size * size
        // Start solved, then apply legal pulses. Every generated board is reachable.
        for _ in 0..<40 {
            var board = Array(repeating: true, count: count)
            let taps = level == 1 ? [4] : Array((0..<count).shuffled(using: &random).prefix(min(count - 2, 2 + level / 3)))
            for tap in taps { pulse(&board, size: size, at: tap) }
            if !board.allSatisfy({ $0 }), let solution = solve(board, size: size), solution.count >= (level == 1 ? 1 : 2) {
                return CoralPuzzle(level: level, size: size, cells: board)
            }
        }
        var board = Array(repeating: true, count: count)
        pulse(&board, size: size, at: count / 2)
        return CoralPuzzle(level: level, size: size, cells: board)
    }

    func affected(at index: Int) -> [Int] {
        uncoveredAffected(at: index).filter { $0 != coverCoral }
    }

    func uncoveredAffected(at index: Int) -> [Int] {
        guard isCoral(index), !isCaged(index) else { return [] }
        let row = index / size, column = index % size
        if isRowCoral(index) || isColumnCoral(index) {
            var targets = Set(coralIndices.filter {
                (isRowCoral(index) ? $0 / size == row : $0 % size == column)
                    && !(lighterCorals ?? []).contains($0)
            })
            targets.formUnion(linkedPartners(of:index).filter { !(lighterCorals ?? []).contains($0) })
            return targets.sorted()
        }
        let offsets: [(Int, Int)] = isBurst(index) ? [(0, 0), (-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1)] :
            isVertical(index) ? [(0, 0), (-1, 0), (1, 0)] :
            currents.contains(index) ? [(0, 0), (0, -1), (0, 1)] :
            stars.contains(index) ? [(0, 0), (-1, -1), (-1, 1), (1, -1), (1, 1)] :
            [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)]
        var targets = Set(offsets.compactMap { dr, dc in
            let r = row + dr, c = column + dc, cell = r * size + c
            return (0..<size).contains(r) && (0..<size).contains(c) && isCoral(cell)
                && !(lighterCorals ?? []).contains(cell) ? cell : nil
        })
        targets.formUnion(linkedPartners(of:index).filter { !(lighterCorals ?? []).contains($0) })
        return targets.sorted()
    }

    mutating func pulse(at index: Int) { for cell in affected(at: index) { cells[cell].toggle() } }

    /// Bud conditions are checked before the ordinary ripple. Older mini rules remain readable.
    mutating func applyTap(at index: Int) {
        if canOpenBud(at: index) { openedBuds = ((openedBuds ?? []) + [index]).sorted() }
        pulse(at: index)
        moves += 1
        if usesMiniPattern { checkMiniMatch(); return }
        if let color = miniColorID(at: index), nextMiniColor == color,
           var lights = miniCells, let patterns = miniPatterns, patterns.indices.contains(color) {
            for miniIndex in patterns[color] where lights.indices.contains(miniIndex) { lights[miniIndex].toggle() }
            miniCells = lights
            miniStep = (miniStep ?? 0) + 1
        }
    }

    func solution() -> [Int]? {
        if hasBuds && !budsOpen { return BloomBudSolver.solution(for: self) }
        if hasCover { return solutionActions()?.filter { $0.kind == .tap }.map(\.index) }
        if usesMiniPattern && !miniMatched { return miniPatternSolution() }
        var projected = cells
        var requiredMiniTaps: [Int] = []
        if hasMiniBoard && !usesMiniPattern {
            let order = miniOrder ?? []
            for color in order.dropFirst(min(max(0, miniStep ?? 0), order.count)) {
                guard let colors = miniColorCorals, colors.indices.contains(color) else { return nil }
                let tap = colors[color]
                for cell in affected(at: tap) { projected[cell].toggle() }
                requiredMiniTaps.append(tap)
            }
        }
        let targets = cells.indices.map { index in
            isCoral(index) ? projected[index] : true
        }
        guard let remaining = Self.solve(targets, size: size,
                                         affected: { affected(at: $0) }) else { return nil }
        return requiredMiniTaps + remaining
    }

    /// A route has taps before and after the match. Its total parity solves the
    /// reef. Taps outside that parity must occur twice. For each final parity,
    /// a 16-state shortest path finds the cheapest way to reach the four-light
    /// target (zero cost for a tap already needed, two for an extra pair).
    /// This minimizes both stages together, rather than prescribing an opener.
    private func miniPatternSolution() -> [Int]? {
        guard let colors = miniColorCorals, let target = miniCells else { return nil }
        let delta = colors.enumerated().reduce(0) { $0 | (cells[$1.element] == target[$1.offset] ? 0 : 1 << $1.offset) }
        let taps = coralIndices.filter { !isCaged($0) }
        let masks = cells.indices.map { tap in
            let changed = affected(at: tap)
            return colors.enumerated().reduce(0) { $0 | (changed.contains($1.element) ? 1 << $1.offset : 0) }
        }
        let finalCells = cells.indices.map { isCoral($0) ? cells[$0] : true }
        return Self.solve(finalCells, size: size, affected: { affected(at: $0) }, candidatePath: { finalParity in
            var distance = Array(repeating: Int.max, count: 16)
            var visited = Set<Int>(), paths = Array(repeating: [Int](), count: 16)
            distance[0] = 0
            for _ in 0..<16 {
                guard let state = (0..<16).filter({ !visited.contains($0) && distance[$0] != Int.max })
                    .min(by: { distance[$0] < distance[$1] }) else { break }
                if state == delta {
                    let beforeParity = paths[state].reduce(UInt64(0)) { $0 ^ (UInt64(1) << $1) }
                    // Zero-cost paths may repeat a tap. Cancel those pairs;
                    // only parity matters before the match, just as on the reef.
                    var seen = Set<Int>()
                    let before = paths[state].filter { beforeParity & (UInt64(1) << $0) != 0 && seen.insert($0).inserted }
                    let after = taps.filter { (finalParity ^ beforeParity) & (UInt64(1) << $0) != 0 }
                    return before + after
                }
                visited.insert(state)
                for tap in taps where masks[tap] != 0 {
                    let next = state ^ masks[tap]
                    let cost = finalParity & (UInt64(1) << tap) == 0 ? 2 : 0
                    if !visited.contains(next) && distance[state] + cost < distance[next] {
                        distance[next] = distance[state] + cost
                        paths[next] = paths[state] + [tap]
                    }
                }
            }
            return nil
        })
    }

    /// Cover placements are free actions; the search minimizes paid coral taps.
    func solutionActions() -> [BloomMove]? {
        if hasCover { return BloomCoverSolver.shared.solution(for: self) }
        return solution()?.map { BloomMove(kind: .tap, index: $0) }
    }

    mutating func revealEnding(from actions: [BloomMove]) {
        futureTellerFinalTap = actions.last(where: { $0.kind == .tap })?.index
        futureTellerCoverCoral = hasCover ? (actions.last(where: { $0.kind == .cover })?.index ?? coverCoral) : nil
    }

    /// Build the one-tap-from-winning target independently of the live cells.
    /// With reversible pulses, any legal final pulse is reachable from a solvable board.
    var futureTellerBoard: CoralPuzzle? {
        guard let final = futureTellerFinalTap, isCoral(final) else { return nil }
        var target = self
        if hasCover { target.coverCoral = futureTellerCoverCoral ?? coverCoral }
        guard !target.affected(at: final).isEmpty || target.isBud(final) else { return nil }
        target.cells = Array(repeating: true, count: cells.count)
        if hasBuds {
            target.openedBuds = budCorals?.filter { $0 != final || !target.affected(at: final).isEmpty }.sorted()
        }
        if usesMiniPattern {
            target.miniStep = 1
        } else if let miniCells {
            target.miniCells = Array(repeating: true, count: miniCells.count)
            target.miniStep = miniOrder?.count ?? miniStep
            if let color = miniColorID(at: final),
               miniOrder?.last == color, let patterns = miniPatterns, patterns.indices.contains(color) {
                if var lights = target.miniCells {
                    for miniIndex in patterns[color] where lights.indices.contains(miniIndex) {
                        lights[miniIndex].toggle()
                    }
                    target.miniCells = lights
                }
                target.miniStep = max(0, (miniOrder?.count ?? 1) - 1)
            }
        }
        // Present the exact one-move-before-win state.
        target.pulse(at: final)
        target.moves = 0
        target.countedMoves = nil; target.undoTap = nil; target.undoTapRefundable = nil
        target.recording = nil; target.history = []; target.rewarded = false
        return target
    }

    static func neighbors(size: Int, at index: Int) -> [Int] {
        let row = index / size, column = index % size
        return [(0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)].compactMap { dr, dc in
            let r = row + dr, c = column + dc
            return (0..<size).contains(r) && (0..<size).contains(c) ? r * size + c : nil
        }
    }

    static func pulse(_ board: inout [Bool], size: Int, at index: Int) {
        for cell in neighbors(size: size, at: index) { board[cell].toggle() }
    }

    // Gaussian elimination over GF(2), then minimize over the null space so a
    // hint follows the shortest remaining solution and respects the tap budget.
    static func solve(_ cells: [Bool], size: Int, affected: ((Int) -> [Int])? = nil,
                      requiredTapParity: Int? = nil, candidatePath: ((UInt64) -> [Int]?)? = nil) -> [Int]? {
        let count = size * size
        guard count < 63, cells.count == count else { return nil }
        let rhs = UInt64(1) << count
        var rows = (0..<count).map { cells[$0] ? UInt64(0) : rhs }
        let effects = (0..<count).map { affected?($0) ?? neighbors(size: size, at: $0) }
        for move in 0..<count {
            for cell in effects[move] { rows[cell] |= UInt64(1) << move }
        }
        if let requiredTapParity {
            var parityRow = requiredTapParity.isMultiple(of: 2) ? UInt64(0) : rhs
            for move in 0..<count where !effects[move].isEmpty { parityRow |= UInt64(1) << move }
            rows.append(parityRow)
        }
        var rank = 0
        var pivots: [Int] = []
        for column in 0..<count {
            guard let pivot = (rank..<rows.count).first(where: { rows[$0] & (UInt64(1) << column) != 0 }) else { continue }
            rows.swapAt(rank, pivot)
            for row in rows.indices where row != rank && rows[row] & (UInt64(1) << column) != 0 {
                rows[row] ^= rows[rank]
            }
            pivots.append(column)
            rank += 1
        }
        if rows.contains(where: { $0 & (rhs - 1) == 0 && $0 & rhs != 0 }) { return nil }
        var best = pivots.enumerated().reduce(UInt64(0)) { mask, pair in
            mask | (rows[pair.offset] & rhs != 0 ? UInt64(1) << pair.element : 0)
        }
        let freeColumns = (0..<count).filter { column in
            !pivots.contains(column) && !effects[column].isEmpty
        }
        let basis = freeColumns.map { column in
            pivots.enumerated().reduce(UInt64(1) << column) { mask, pair in
                mask | (rows[pair.offset] & (UInt64(1) << column) != 0 ? UInt64(1) << pair.element : 0)
            }
        }
        var bestPath: [Int]? = candidatePath?(best)
        func search(_ position: Int, _ candidate: UInt64) {
            if position == basis.count {
                if let candidatePath {
                    if let path = candidatePath(candidate), bestPath == nil || path.count < bestPath!.count { bestPath = path }
                } else if candidate.nonzeroBitCount < best.nonzeroBitCount { best = candidate }
                return
            }
            search(position + 1, candidate)
            search(position + 1, candidate ^ basis[position])
        }
        search(0, best)
        if candidatePath != nil { return bestPath }
        return (0..<count).filter { best & (UInt64(1) << $0) != 0 }
    }
}

/// Exact order-aware search. Linear ripple parity gives an admissible lower bound:
/// every unopened bud must be tapped, even when that needs an extra pair of taps.
/// Iterative deepening proves the shortest physical route; no prescribed bud order.
private enum BloomBudSolver {
    struct State: Hashable { let lights: UInt64; let open: UInt64 }
    static func solution(for puzzle: CoralPuzzle) -> [Int]? {
        guard !puzzle.hasCover, !puzzle.hasMiniBoard else { return nil }
        let taps = puzzle.coralIndices.filter { !puzzle.isCaged($0) }
        let buds = puzzle.budCorals ?? []
        func bit(_ i: Int) -> UInt64 { UInt64(1) << i }
        let allBuds = buds.reduce(UInt64(0)) { $0 | bit($1) }
        let initiallyOpen = (puzzle.openedBuds ?? []).reduce(UInt64(0)) { $0 | bit($1) }
        let start = puzzle.coralIndices.reduce(UInt64(0)) { $0 | (puzzle.cells[$1] ? bit($1) : 0) }
        let effects = puzzle.cells.indices.map { i in puzzle.affected(at: i).reduce(UInt64(0)) { $0 | bit($1) } }
        let gates = puzzle.cells.indices.map { i in puzzle.budNeighbors(at: i).reduce(UInt64(0)) { $0 | bit($1) } }
        let target = puzzle.cells.indices.map { puzzle.isCoral($0) ? puzzle.cells[$0] : true }
        var finals = Set<UInt64>()
        guard CoralPuzzle.solve(target, size: puzzle.size, affected: { puzzle.affected(at: $0) }, candidatePath: { parity in
            finals.insert(parity); return []
        }) != nil else { return nil }
        // A fully lighter-held bud can open without changing any lights. Its
        // direct tap is still meaningful, so include that zero-effect variable.
        for bud in buds where effects[bud] == 0 {
            for parity in Array(finals) { finals.insert(parity ^ bit(bud)) }
        }
        let finalParities = finals.sorted()
        // A constructive bound also detects an unreachable neighbor condition.
        // Opening a bud never changes the legal ripple space for later buds.
        var witness = puzzle, upper: [Int] = []
        for bud in buds where !witness.isBudOpen(bud) {
            let neighbors = Set(witness.budNeighbors(at: bud))
            let partial = witness.cells.indices.map { neighbors.contains($0) ? witness.cells[$0] : true }
            guard let prepare = CoralPuzzle.solve(partial, size: witness.size,
                affected: { witness.affected(at: $0).filter { neighbors.contains($0) } }) else { return nil }
            for tap in prepare { witness.applyTap(at: tap); upper.append(tap) }
            witness.applyTap(at: bud); upper.append(bud)
        }
        let finish = witness.cells.indices.map { witness.isCoral($0) ? witness.cells[$0] : true }
        guard let tail = CoralPuzzle.solve(finish, size: witness.size, affected: { witness.affected(at: $0) }) else { return nil }
        upper += tail
        func lower(_ parity: UInt64, _ open: UInt64) -> Int {
            let required = allBuds & ~open
            return finalParities.map { final in
                let remaining = final ^ parity
                return remaining.nonzeroBitCount + 2 * (required & ~remaining).nonzeroBitCount
            }.min()!
        }
        var bound = lower(0, initiallyOpen)
        while bound <= upper.count {
            var seen: [State: Int] = [:], path: [Int] = [], answer: [Int]?
            var nextBound = Int.max
            func search(_ lights: UInt64, _ open: UInt64, _ parity: UInt64, _ previous: Int) -> Bool {
                let cost = path.count + lower(parity, open)
                if cost > bound { nextBound = min(nextBound, cost); return false }
                if open == allBuds {
                    let remaining = finalParities.map { $0 ^ parity }.min {
                        $0.nonzeroBitCount == $1.nonzeroBitCount ? $0 < $1 : $0.nonzeroBitCount < $1.nonzeroBitCount
                    }!
                    answer = path + taps.filter { remaining & bit($0) != 0 }
                    return true
                }
                let state = State(lights: lights, open: open)
                if let depth = seen[state], depth <= path.count { return false }
                seen[state] = path.count
                // Promising order is only an internal search optimization. The UI
                // never displays readiness, a next bud, or a sequence to follow.
                var choices: [(Int, UInt64, Int)] = []
                for tap in taps {
                    let tapBit = bit(tap)
                    let opens = (allBuds & tapBit) != 0 && (lights & gates[tap]) == gates[tap]
                    if tap == previous && (!opens || (open & tapBit) != 0) { continue }
                    let nextOpen: UInt64 = opens ? (open | tapBit) : open
                    let estimate: Int = lower(parity ^ tapBit, nextOpen)
                    choices.append((tap, nextOpen, estimate))
                }
                choices.sort { a, b in a.2 == b.2 ? a.0 < b.0 : a.2 < b.2 }
                for (tap, nextOpen, _) in choices {
                    path.append(tap)
                    if search(lights ^ effects[tap], nextOpen, parity ^ bit(tap), nextOpen == open ? tap : -1) { return true }
                    path.removeLast()
                }
                return false
            }
            if search(start, initiallyOpen, 0, -1) { return answer }
            if nextBound == Int.max { return nil }
            bound = nextBound
        }
        return upper
    }
}

private enum BloomPack {
    static let levels: [CoralPuzzle] = {
        guard let url = Bundle.main.url(forResource: "BloomLevels", withExtension: "json"),
              let data = try? Data(contentsOf: url),
              let levels = try? JSONDecoder().decode([CoralPuzzle].self, from: data) else { return [] }
        return levels
    }()
}

private struct ReefRandom: RandomNumberGenerator {
    var seed: UInt64
    mutating func next() -> UInt64 {
        seed &+= 0x9E3779B97F4A7C15
        var value = seed
        value = (value ^ (value >> 30)) &* 0xBF58476D1CE4E5B9
        value = (value ^ (value >> 27)) &* 0x94D049BB133111EB
        return value ^ (value >> 31)
    }
}

/// A cover can move freely before every tap, so its position is an action, not
/// an extra search dimension. Each edge is a legal pulse with one coral held.
/// Authored cover reefs have at most 16 coral: exhaustive BFS proves minimum
/// tap counts and remains bounded after arbitrary play or lighter placements.
private final class BloomCoverSolver: @unchecked Sendable {
    static let shared = BloomCoverSolver()
    private struct Variant { let mask: Int; let tap: Int; let cover: Int }
    private struct Table { let distances: [UInt8]; let variants: [Variant] }
    private let lock = NSLock()
    private var tables: [[Int]: Table] = [:]

    func solution(for puzzle: CoralPuzzle) -> [BloomMove]? {
        let coral = puzzle.coralIndices
        guard let initialCover = puzzle.coverCoral, coral.contains(initialCover),
              coral.count <= 16, !puzzle.hasMiniBoard else { return nil }
        let bitFor = Dictionary(uniqueKeysWithValues: coral.enumerated().map { ($0.element, 1 << $0.offset) })
        let pulses = coral.map { index in
            puzzle.uncoveredAffected(at: index).reduce(0) { $0 | (bitFor[$1] ?? 0) }
        }
        let key = [puzzle.size, coral.count] + coral + pulses
        lock.lock()
        let table: Table
        if let cached = tables[key] { table = cached }
        else {
            var variants: [Variant] = []
            for (offset, tap) in coral.enumerated() where !puzzle.isCaged(tap) {
                for cover in coral {
                    let bit = bitFor[cover]!
                    let mask = pulses[offset] & ~bit
                    if mask != 0 { variants.append(.init(mask: mask, tap: tap, cover: cover)) }
                }
            }
            let edges = Array(Set(variants.map(\.mask))).sorted()
            var distances = [UInt8](repeating: .max, count: 1 << coral.count)
            distances[0] = 0
            var queue = [Int](repeating: 0, count: distances.count)
            var head = 0, tail = 1
            while head < tail {
                let state = queue[head]; head += 1
                let nextDistance = distances[state] + 1
                for edge in edges {
                    let next = state ^ edge
                    if distances[next] == .max {
                        distances[next] = nextDistance
                        queue[tail] = next; tail += 1
                    }
                }
            }
            table = Table(distances: distances, variants: variants)
            if tables.count >= 8 { tables.removeAll(keepingCapacity: true) }
            tables[key] = table
        }
        lock.unlock()
        var state = coral.reduce(0) { $0 | (puzzle.cells[$1] ? 0 : bitFor[$1]!) }
        guard table.distances[state] != .max else { return nil }
        var cover = initialCover, result: [BloomMove] = []
        while state != 0 {
            let distance = table.distances[state]
            let candidates = table.variants.filter { table.distances[state ^ $0.mask] == distance - 1 }
            guard let next = candidates.first(where: { $0.cover == cover }) ?? candidates.first else { return nil }
            if next.cover != cover {
                result.append(.init(kind: .cover, index: next.cover)); cover = next.cover
            }
            result.append(.init(kind: .tap, index: next.tap))
            state ^= next.mask
        }
        return result
    }
}

struct BloomMove: Codable, Equatable {
    enum Kind: String, Codable { case tap, lighter, cover }
    var kind: Kind
    var index: Int
}

struct BloomRecording: Codable {
    var initialCells: [Bool]
    var moves: [BloomMove] = []
    var initialMiniCells: [Bool]? = nil
    var initialMiniStep: Int? = nil
    var initialOpenedBuds: [Int]? = nil
    var initialCoverCoral: Int? = nil
}

struct BloomMoveFrame {
    var cells: [Bool]
    var held: [Int]
    var move: BloomMove?
    var affected: [Int]
    var taps: Int
    var miniCells: [Bool]? = nil
    var miniStep: Int? = nil
    var openedBuds: [Int]? = nil
    var coverCoral: Int? = nil
}

extension CoralPuzzle {
    /// Called before a successful action; the recording shares its save transaction.
    /// An older in-progress attempt cannot have its missing actions reconstructed.
    mutating func record(_ move: BloomMove) {
        if recording == nil {
            guard moves == 0, (lighterCorals ?? []).isEmpty else { return }
            recording = BloomRecording(initialCells: cells, initialMiniCells: miniCells, initialMiniStep: miniStep,
                                       initialOpenedBuds: openedBuds, initialCoverCoral: coverCoral)
        }
        guard (recording?.moves.count ?? 0) < 4096 else { recording = nil; return }
        recording?.moves.append(move)
    }

    /// Pure playback, with the same rules as real play, including held-on lighters.
    var recordedFrames: [BloomMoveFrame]? {
        guard let recording, recording.initialCells.count == cells.count,
              !recording.moves.isEmpty, recording.moves.count <= 4096,
              recording.initialMiniCells?.count == miniCells?.count,
              (stones + (gaps ?? [])).allSatisfy({ recording.initialCells[$0] }) else { return nil }
        var board = self
        board.cells = recording.initialCells
        board.moves = 0
        board.openedBuds = recording.initialOpenedBuds
        board.coverCoral = recording.initialCoverCoral
        guard board.hasCover == hasCover,
              board.coverCoral.map({ board.isCoral($0) }) ?? true,
              Set(board.openedBuds ?? []).isSubset(of: Set(budCorals ?? [])),
              Set(board.openedBuds ?? []).count == (board.openedBuds ?? []).count else { return nil }
        if board.hasMiniBoard {
            board.miniCells = recording.initialMiniCells ?? board.miniCells
            board.miniStep = recording.initialMiniStep ?? 0
        }
        board.lighterCorals = []
        board.recording = nil
        var result = [BloomMoveFrame(cells: board.cells, held: [], move: nil, affected: [], taps: 0,
                                     miniCells: board.miniCells, miniStep: board.miniStep, openedBuds: board.openedBuds, coverCoral: board.coverCoral)]
        for move in recording.moves {
            guard board.isCoral(move.index), !board.isComplete else { return nil }
            let affected: [Int]
            switch move.kind {
            case .tap:
                guard !board.isCaged(move.index) else { return nil }
                affected = board.affected(at: move.index)
                board.applyTap(at: move.index)
            case .lighter:
                guard board.canLight(move.index) else { return nil }
                affected = [move.index]
                board.cells[move.index] = true
                board.lighterCorals = (board.lighterCorals ?? []) + [move.index]
                board.checkMiniMatch()
            case .cover:
                guard board.hasCover, !board.isCovered(move.index) else { return nil }
                board.coverCoral = move.index
                affected = []
            }
            result.append(.init(cells: board.cells, held: board.lighterCorals ?? [],
                                move: move, affected: affected, taps: board.moves,
                                miniCells: board.miniCells, miniStep: board.miniStep, openedBuds: board.openedBuds, coverCoral: board.coverCoral))
        }
        guard board.cells == cells, board.moves == moves,
              board.miniCells == miniCells, board.miniStep == miniStep, board.openedBuds == openedBuds, board.coverCoral == coverCoral,
              Set(board.lighterCorals ?? []) == Set(lighterCorals ?? []) else { return nil }
        return result
    }

    /// No shared store, rewards or life state: a disposable attempt at this board.
    func freePractice() -> CoralPuzzle {
        var board = CoralPuzzle.make(level: level)
        if let recording, recordedFrames != nil {
            board = self
            board.cells = recording.initialCells
            board.openedBuds = recording.initialOpenedBuds
            board.coverCoral = recording.initialCoverCoral
            if board.hasMiniBoard {
                board.miniCells = recording.initialMiniCells ?? board.miniCells
                board.miniStep = recording.initialMiniStep ?? 0
            }
        }
        board.moves = 0; board.countedMoves = nil; board.undoTap = nil; board.undoTapRefundable = nil
        board.history = []; board.recording = nil
        board.rewarded = false; board.pearlTarget = nil; board.extraTaps = nil
        board.lighterCorals = nil; board.revealedHint = nil
        board.revealedCover = nil; board.futureTellerCoverCoral = nil
        board.futureTellerFinalTap = nil; board.earnedFutureTeller = nil
        board.earnedHint = nil; board.earnedHints = nil; board.earnedShot = nil; board.earnedShots = nil
        board.earnedLighter = nil; board.earnedLifeGift = nil; board.earnedCurrentAdder = nil; board.earnedBouncyBlock = nil
        board.attemptStarted = nil; board.unlimitedLifeAttempt = nil; board.lifeLossHandled = nil
        return board
    }
}


/// Retained after advancing for future Pro statistics; not a second reward score.
struct BloomTapTotals: Codable, Equatable {
    let total: Int
    let counted: Int
    var valid: Bool { total >= 0 && counted >= 0 && counted <= total && (total - counted).isMultiple(of: 2) }
}


/// Playback preference: 0 is the relaxed pace, 1 is the earlier quick pace.
/// Phase measures initial hold, actual move intervals, then the final hold.
struct BloomPlaybackTiming: Equatable {
    let moveCount: Int
    let speed: Double
    init(moveCount: Int, speed: Double) {
        self.moveCount = max(0, moveCount)
        self.speed = speed.isFinite ? min(1, max(0, speed)) : 0.5
    }
    private func blend(_ slow: Double, _ fast: Double) -> Double { slow + (fast - slow) * speed }
    var interval: Double {
        let count = Double(max(1, moveCount))
        return blend(min(380, max(220, 6800 / count)), min(240, max(100, 4200 / count)))
    }
    var lead: Double { blend(650, 450) }
    var tail: Double { blend(1400, 1100) }
    var finalPhase: Double { Double(moveCount) + 2 }
    var duration: Double { lead + Double(moveCount) * interval + tail }
    func phase(at milliseconds: Double) -> Double {
        let t = max(0, milliseconds)
        if t < lead { return t / lead }
        let end = lead + Double(moveCount) * interval
        if t < end { return 1 + (t - lead) / interval }
        return min(finalPhase, Double(moveCount) + 1 + (t - end) / tail)
    }
    func time(at phase: Double) -> Double {
        let p = min(finalPhase, max(0, phase))
        if p < 1 { return p * lead }
        if p < Double(moveCount) + 1 { return lead + (p - 1) * interval }
        return lead + Double(moveCount) * interval + (p - Double(moveCount) - 1) * tail
    }
}

/// Anchors the current action and its in-flight ripple when speed or pause changes.
struct BloomPlaybackCursor {
    private(set) var timing: BloomPlaybackTiming
    private(set) var settledPhase = 0.0
    private var began: Date?
    init(timing: BloomPlaybackTiming) { self.timing = timing }
    func phase(at now: Date) -> Double {
        let elapsed = began.map { max(0, now.timeIntervalSince($0) * 1000) } ?? 0
        return timing.phase(at: timing.time(at: settledPhase) + elapsed)
    }
    mutating func update(timing: BloomPlaybackTiming, running: Bool, at now: Date) {
        settledPhase = phase(at: now)
        self.timing = timing
        began = running ? now : nil
    }
    func remaining(at now: Date) -> Double { max(0, timing.duration - timing.time(at: phase(at: now))) }
}

/// Optional teaching content. Exercises are disposable CoralPuzzle values and
/// never own a store, spend inventory, or participate in campaign rewards.
enum BloomStrategy: String, CaseIterable, Identifiable {
    case rows, bottom, fiveWide, directions, links, pattern, buds
    static let allCases: [BloomStrategy] = [.rows, .bottom, .fiveWide, .directions, .links, .buds]
    var id: String { rawValue }
    var schoolWorld: Int {
        switch self { case .rows, .bottom, .fiveWide: 1; case .directions, .links, .pattern, .buds: 2 }
    }
    var title: String {
        switch self {
        case .rows: "Work down the rows"
        case .bottom: "Fix the bottom row"
        case .fiveWide: "Five-wide endings"
        case .directions: "Choose the right ripple"
        case .links: "Plan a linked tap"
        case .buds: "Plan your buds"
        case .pattern: "Match a mini pattern"
        }
    }
    var advice: String {
        switch self {
        case .rows: "On a plain square reef, start at the top. For each unlit coral, tap directly below it. Finish that row, then work down. Lower rows leave the rows you finished alone."
        case .bottom: "If only the bottom row is unlit, look up its pattern. Tap the matching top-row columns, then work down again. This guide is for plain 3×3 reefs."
        case .fiveWide: "A plain 5×5 reef has its own bottom-row patterns. Match the dark lights in the guide, tap those top-row columns, then work down again."
        case .directions: "A left/right coral reaches across its row. Use its narrower ripple when you want to leave the coral above and below alone."
        case .links: "A linked tap also flips its partner. The partner does not send another ripple. Plan for both changes."
        case .buds: "Light a bud’s side neighbors before tapping it. Opening it sends a normal ripple, so check which neighbors the next bud will need. Open buds stay open, even when their lights go out. Open every bud and light every coral to win."
        case .pattern: "Match the four numbered coral to the target, including its OFF lights. Any ripple can help. The match stays saved while you finish lighting the reef."
        }
    }
    func isUnlocked(in progress: FirstReefProgress) -> Bool {
        ReefCove.school(forWorld: schoolWorld)?.isDiscovered(in: progress) == true
    }
    var teachesRows: Bool { self == .rows || self == .bottom || self == .fiveWide }
    var hasBottomGuide: Bool { self == .bottom || self == .fiveWide }
    func teachingSteps() -> [BloomTeachingStep] {
        let p = puzzle(challenge: false)
        if teachesRows { return BloomRowChase.teachingSteps(for: p) ?? [] }
        return (p.solution() ?? []).map { .init(tap: $0, text: "Tap the gold ring and watch what changes.") }
    }
    func puzzle(challenge: Bool, variation: Int = 0) -> CoralPuzzle {
        if self == .buds {
            if challenge { return CoralPuzzle.make(level: 150).freePractice() }
            var p = CoralPuzzle(level: 150, size: 3, cells: Array(repeating: true, count: 9))
            p.budCorals = [4]; p.openedBuds = []; p.feature = "bud"; p.tapLimit = 60
            p.pulse(at: 0); p.pulse(at: 4)
            return p
        }
        let size = self == .fiveWide ? 5 : 3
        var p = CoralPuzzle(level: 1, size: size, cells: Array(repeating: true, count: size * size))
        if self == .bottom || self == .fiveWide {
            let patterns = self == .bottom ? [5,2,1,6,4,7,3] : [17,10,13,22,27,28,7]
            let mask = challenge ? patterns[max(0, variation) % patterns.count] : (self == .bottom ? 3 : 7)
            for col in 0..<size where mask & (1 << col) != 0 { p.cells[(size - 1) * size + col] = false }
            p.tapLimit = 100
            return p
        }
        let taps: [Int]
        switch self {
        case .rows: taps = challenge ? [4,6,8] : [3,5,7]
        case .bottom, .fiveWide: taps = []
        case .directions: p.currents = [4]; taps = challenge ? [1,4,7] : [4]
        case .links: p.linkedPairs = [[0,8]]; taps = challenge ? [0,4,6] : [0]
        case .buds: taps = [] // Returned above.
        case .pattern:
            taps = challenge ? [0,4,8] : [1,4,7]
            p.miniPatternMatching = true; p.miniColorCorals = [0,2,6,8]; p.miniStep = 0
        }
        for tap in taps { p.pulse(at: tap) }
        if self == .pattern {
            var matching = p; matching.pulse(at: 1)
            p.miniCells = p.miniColorCorals!.map { matching.cells[$0] }
        }
        p.tapLimit = 60
        return p
    }
}


struct BloomTeachingStep {
    let tap: Int
    let text: String
}

/// The row method applies only to unmodified, square, ordinary-coral boards.
/// Keep size-specific bottom corrections derived from the game's own ripples.
enum BloomRowChase {
    struct Ending: Identifiable {
        let size: Int
        let darkMask: Int
        let topColumns: [Int] // zero-based, left to right
        var id: Int { darkMask }
    }
    static func supports(_ p: CoralPuzzle) -> Bool {
        (2...5).contains(p.size) && p.coralCount == p.size * p.size && p.stones.isEmpty
            && p.currents.isEmpty && p.stars.isEmpty && (p.verticals ?? []).isEmpty
            && !p.hasLineCorals && (p.burstCorals ?? []).isEmpty && (p.linkedPairs ?? []).isEmpty
            && (p.cagedCorals ?? []).isEmpty && !p.hasMiniBoard && !p.hasBuds && !p.hasCover
            && (p.lighterCorals ?? []).isEmpty
    }
    private static func chase(_ p: inout CoralPuzzle) -> [BloomTeachingStep] {
        var steps: [BloomTeachingStep] = []
        for row in 0..<(p.size - 1) {
            for col in 0..<p.size where !p.cells[row * p.size + col] {
                let tap = (row + 1) * p.size + col
                steps.append(.init(tap: tap, text: "Row \(row + 1), column \(col + 1) is unlit. Tap directly below it."))
                p.pulse(at: tap)
            }
        }
        return steps
    }
    static func bottomMask(_ p: CoralPuzzle) -> Int {
        (0..<p.size).reduce(0) { $0 | (p.cells[(p.size - 1) * p.size + $1] ? 0 : 1 << $1) }
    }
    static func endings(size: Int) -> [Ending] {
        guard (2...5).contains(size) else { return [] }
        var corrections: [Int: [Int]] = [:]
        for topMask in 0..<(1 << size) {
            var p = CoralPuzzle(level: 1, size: size, cells: Array(repeating: true, count: size * size))
            let columns = (0..<size).filter { topMask & (1 << $0) != 0 }
            for col in columns { p.pulse(at: col) }
            _ = chase(&p)
            let bottom = bottomMask(p)
            if corrections[bottom] == nil || columns.count < corrections[bottom]!.count { corrections[bottom] = columns }
        }
        return corrections.keys.filter { $0 != 0 }.sorted().map { .init(size: size, darkMask: $0, topColumns: corrections[$0]!) }
    }
    static func teachingSteps(for puzzle: CoralPuzzle) -> [BloomTeachingStep]? {
        guard supports(puzzle) else { return nil }
        var p = puzzle
        var steps = chase(&p)
        if p.isComplete { return steps }
        guard let correction = endings(size: p.size).first(where: { $0.darkMask == bottomMask(p) }) else { return nil }
        let columns = correction.topColumns.map { String($0 + 1) }.joined(separator: ", ")
        for col in correction.topColumns {
            steps.append(.init(tap: col, text: "For this bottom pattern, tap top-row columns \(columns), then work down again. Next: column \(col + 1)."))
            p.pulse(at: col)
        }
        steps += chase(&p)
        return p.isComplete ? steps : nil
    }
}
