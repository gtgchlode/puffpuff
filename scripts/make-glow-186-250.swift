import Foundation

// Author only the approved extension. Original 1–185 entries are preserved.
// Build with the game model; shortest solutions use the production rule engine.
@main struct MakeGlowExtension {
    struct Random: RandomNumberGenerator {
        var seed: UInt64
        mutating func next() -> UInt64 {
            seed = seed &* 6364136223846793005 &+ 1442695040888963407
            return seed
        }
        mutating func integer(_ range: Range<Int>) -> Int { range.lowerBound + Int(next() >> 32) % range.count }
    }
    static let plan = """
186|Directions|ud,lr
187|Directions|ud,peb:2
188|Directions|lr,diag
189|Directions|pair,ud
190|Directions|ud:2,lr:2
191|Bursts and cages|burst,peb:2
192|Bursts and cages|burst,pair
193|Bursts and cages|cage,diag
194|Bursts and cages|burst
195|Bursts and cages|burst,cage
196|Mini-board returns|mini
197|Mini-board returns|mini,peb:2
198|Mini-board returns|mini,ud
199|Mini-board returns|mini,lr,peb:2
200|Mini-board returns|mini,row,peb:2
201|Meet the cover|cover
202|Meet the cover|cover
203|Meet the cover|cover,peb:2
204|Meet the cover|cover,ud
205|Meet the cover|cover,lr
206|Linked combinations|pair,diag
207|Linked combinations|mini,pair,lr
208|Linked combinations|trio,peb:2
209|Linked combinations|ud,lr
210|Linked combinations|mini,pair,col
211|Reach the cages|cage:2,ud
212|Reach the cages|cage,diag
213|Reach the cages|mini,cage,peb:2
214|Reach the cages|cage,pair
215|Reach the cages|cage:2,row
216|Mini-board combinations|mini,ud,peb:2
217|Mini-board combinations|mini,diag
218|Mini-board combinations|mini,pair
219|Mini-board combinations|lr,peb:2
220|Mini-board combinations|mini,cage
221|Cover practice|cover,diag
222|Cover practice|cover,row
223|Cover practice|cover,ud,lr
224|Cover practice|plain
225|Cover practice|cover,burst,peb:2
226|Rows and columns|mini,row,col
227|Rows and columns|row,cage
228|Rows and columns|col,pair
229|Rows and columns|mini,row,peb:2
230|Rows and columns|row,col,burst
231|Links revisited|pair,burst
232|Links revisited|mini,trio,lr
233|Links revisited|pair:2,diag
234|Links revisited|burst,peb:2
235|Links revisited|trio,cage
236|Mini-board planning|mini,col
237|Mini-board planning|mini,burst
238|Mini-board planning|mini,diag,peb:2
239|Mini-board planning|ud,lr
240|Mini-board planning|mini,pair,cage
241|Careful directions|cover,ud
242|Careful directions|diag,cage
243|Careful directions|cover,lr,peb:2
244|Careful directions|mini,pair,row
245|Careful directions|ud,lr,diag
246|Final combinations|cover,burst
247|Final combinations|mini,diag
248|Final combinations|pair:2,cage
249|Final combinations|plain
250|Final combinations|trio,row,col,burst,cage,peb:2
"""

    static func main() throws {
        let root = URL(fileURLWithPath: CommandLine.arguments[1])
        let original = try Data(contentsOf: root.appendingPathComponent("puffpuff/Resources/BloomLevels.json"))
        let old = try JSONDecoder().decode([CoralPuzzle].self, from: original).filter { $0.level <= 185 }
        precondition(old.count == 185)
        var authored: [CoralPuzzle] = [], report: [String] = [], audit: [[String: Any]] = []
        var random = Random(seed: 20261113250)
        let names = ["ud":"up/down", "lr":"left/right", "diag":"diagonal", "row":"whole-row", "col":"whole-column",
                     "burst":"burst", "pair":"linked pair", "trio":"linked trio", "cage":"caged coral", "peb":"pebble",
                     "mini":"mini-board", "cover":"movable cover", "plain":"ordinary coral only"]
        for line in plan.split(separator: "\n") {
            let columns = line.split(separator: "|").map(String.init)
            let level = Int(columns[0])!
            let items = columns[2].split(separator: ",").map { item -> (String, Int) in
                let parts = item.split(separator: ":").map(String.init)
                return (parts[0], parts.count > 1 ? Int(parts[1])! : 1)
            }
            let kinds = Dictionary(uniqueKeysWithValues: items)
            let cover = kinds["cover"] != nil, mini = kinds["mini"] != nil
            let breather = [194,209,219,224,234,239,249].contains(level)
            let size = [200,250].contains(level) ? 6 : [196,201].contains(level) ? 3 :
                (202...205).contains(level) || breather ? 4 : 5
            let tapLimit = level < 200 ? 42 : max(30,40 - ((level - 200)/10)*2)
            var chosen: (CoralPuzzle,[BloomMove])?
            for layoutAttempt in 0..<80 where chosen == nil {
                var p = CoralPuzzle(level:level,size:size,cells:Array(repeating:true,count:size*size))
                p.tapLimit=tapLimit; p.contentRevision=16; p.specialLevel=[200,250].contains(level) ? true : nil
                if cover {
                    p.gaps = size == 3 ? [0,2] : size == 5 ? [0,1,4,5,9,15,19,20,24] : []
                } else if breather && size == 4 {
                    p.gaps = [0,3,12,15]
                } else if size == 5 && level % 3 != 0 {
                    p.gaps = level % 3 == 1 ? [0,4,20,24] : [0,1,4,19,20,23,24]
                }
                var available = p.cells.indices.filter { !p.isGap($0) }.shuffled(using:&random)
                func take(_ count:Int) -> [Int] {
                    let result=Array(available.prefix(count)); available.removeFirst(count); return result
                }
                p.stones=take(kinds["peb"] ?? 0)
                p.verticals=take(kinds["ud"] ?? 0); p.currents=take(kinds["lr"] ?? 0)
                p.stars=take(kinds["diag"] ?? 0); p.rowCorals=take(kinds["row"] ?? 0)
                p.columnCorals=take(kinds["col"] ?? 0); p.burstCorals=take(kinds["burst"] ?? 0)
                p.cagedCorals=take(kinds["cage"] ?? 0)
                p.linkedPairs=[]
                for _ in 0..<(kinds["pair"] ?? 0) { p.linkedPairs!.append(take(2)) }
                for _ in 0..<(kinds["trio"] ?? 0) { p.linkedPairs!.append(take(3)) }
                if mini {
                    p.miniColorCorals=take(4); p.miniCells=[false,true,false,true]
                    p.miniPatterns=[[0,3],[1,2],[1],[3]]
                    p.miniOrder=Array(0..<4).shuffled(using:&random); p.miniStep=0
                }
                if cover { p.coverCoral=p.coralIndices[random.integer(0..<p.coralCount)] }
                p.feature=cover ? "cover" : mini ? "mini" : "mixed"
                let taps=p.coralIndices.filter{!p.isCaged($0)}
                let minimum = cover ? (level <= 202 ? 3 : level <= 205 ? 4 : 5) :
                    breather ? 4 : level == 196 ? 5 : level == 250 ? 12 : level >= 220 ? 8 : 6
                let maximum = cover ? (level <= 202 ? 4 : 6) : breather ? 6 : level == 250 ? 14 : minimum+2
                for attempt in 0..<700 where chosen == nil {
                    var candidate=p
                    if cover {
                        // Dark starting coral requires using the cover, not just leaving it parked.
                        for i in candidate.coralIndices { candidate.cells[i] = level == 202 ? false : random.integer(0..<4) == 0 }
                        var uncovered=candidate; uncovered.coverCoral=nil
                        // 202 starts entirely unlit: every fixed cover position
                        // is impossible, proving the cover must move mid-solve.
                        guard level == 202 || uncovered.solution() == nil else { continue }
                    } else {
                        let mandatory=mini ? (p.miniOrder ?? []).map{p.miniColorCorals![$0]} : []
                        let correctionMinimum=max(0,minimum-mandatory.count)
                        let correctionMaximum=max(correctionMinimum+1,maximum-mandatory.count+2)
                        let scramble=mandatory+Array(taps.shuffled(using:&random).prefix(random.integer(correctionMinimum..<correctionMaximum)))
                        for tap in scramble {candidate.pulse(at:tap)}
                    }
                    guard !candidate.isComplete, let actions=candidate.solutionActions() else {continue}
                    let solution=actions.filter{$0.kind == .tap}.map(\.index)
                    guard (minimum...maximum).contains(solution.count) else {continue}
                    let used=Set(solution)
                    let important = (candidate.verticals ?? []) + candidate.currents + candidate.stars +
                        (candidate.rowCorals ?? []) + (candidate.columnCorals ?? []) + (candidate.burstCorals ?? [])
                    guard Set(important).isSubset(of:used),
                          (candidate.linkedPairs ?? []).allSatisfy({!Set($0).isDisjoint(with:used)}),
                          (candidate.cagedCorals ?? []).allSatisfy({!candidate.cells[$0]}) else {continue}
                    if cover {
                        guard actions.contains(where:{$0.kind == .cover}) else {continue}
                        if level == 202 {
                            guard let firstTap=actions.firstIndex(where:{$0.kind == .tap}),
                                  actions.dropFirst(firstTap+1).contains(where:{$0.kind == .cover}) else {continue}
                        }
                    }
                    var replay=candidate
                    for action in actions {
                        if action.kind == .cover {precondition(replay.moveCover(to:action.index))}
                        else {precondition(replay.playTap(at:action.index))}
                    }
                    precondition(replay.isComplete && replay.recordedFrames != nil)
                    chosen=(candidate,actions)
                    _ = attempt
                }
                if chosen == nil && layoutAttempt % 10 == 9 { print("Searching level \(level), layout \(layoutAttempt+1)"); fflush(stdout) }
            }
            guard let (p,actions)=chosen else {fatalError("Could not author level \(level) with requested constraints")}
            let minimum=actions.filter{$0.kind == .tap}.count
            let combo=items.map { $0.0 == "plain" ? names[$0.0]! : "\($0.1) \(names[$0.0]!)" }.joined(separator:", ")
            let shape="\(size)×\(size)\(p.hasGaps ? " shaped reef" : " square reef")"
            let coverNote=cover ? "; \(actions.filter{$0.kind == .cover}.count) free cover moves in this solution" : ""
            let specialNote=p.isSpecialLevel ? "; SPECIAL; extra bonuses TBD" : ""
            let row="\(level) | \(columns[1]) | \(shape) | \(combo) | \(tapLimit) taps; shortest solution \(minimum)\(coverNote)\(specialNote)"
            report.append(row)
            audit.append(["level":level,"theme":columns[1],"combination":combo,"minimumTaps":minimum,
                          "coverMoves":actions.filter{$0.kind == .cover}.count,
                          "actions":actions.map{["kind":$0.kind.rawValue,"index":$0.index]}])
            authored.append(p); print(row); fflush(stdout)
        }
        precondition(authored.count==65)
        precondition(authored.filter{$0.level>=201 && $0.hasMiniBoard}.count==16)
        let encoder=JSONEncoder(); encoder.outputFormatting=[.prettyPrinted,.sortedKeys]
        let newData=try encoder.encode(authored)
        // Keep the original JSON entries byte-for-byte, including their formatting.
        let originalObjects=try JSONSerialization.jsonObject(with:original) as! [[String:Any]]
        let prefix: String
        if originalObjects.count==185 {
            prefix=String(data:original,encoding:.utf8)!.trimmingCharacters(in:.whitespacesAndNewlines).dropLast().trimmingCharacters(in:.whitespacesAndNewlines)
        } else {
            prefix=String(data:try JSONSerialization.data(withJSONObject:Array(originalObjects.prefix(185)),options:[.prettyPrinted,.sortedKeys]),encoding:.utf8)!.dropLast().trimmingCharacters(in:.whitespacesAndNewlines)
        }
        let body=String(data:newData,encoding:.utf8)!.dropFirst()
        try (prefix+",\n"+body+"\n").write(to:root.appendingPathComponent("puffpuff/Resources/BloomLevels.json"),atomically:true,encoding:.utf8)
        try ("puffpuff — levels 186–250\nShortest counts include coral taps only; cover moves are free.\nSolutions verified with production rules. No consumables required.\n\n"+report.joined(separator:"\n")+"\n").write(to:root.appendingPathComponent("GLOW_LEVELS_186-250.txt"),atomically:true,encoding:.utf8)
        try JSONSerialization.data(withJSONObject:audit,options:[.prettyPrinted,.sortedKeys]).write(to:root.appendingPathComponent("Tests/Glow186-250Solutions.json"))
    }
}
