import Foundation
@main struct Author {
    static func main() throws {
        let root=URL(fileURLWithPath:CommandLine.arguments[1])
        let url=root.appendingPathComponent("puffpuff/Resources/BloomLevels.json")
        var boards=try JSONDecoder().decode([CoralPuzzle].self,from:Data(contentsOf:url))
        var audits:[[String:Any]]=[]
        for i in boards.indices where boards[i].hasMiniBoard {
            var p=boards[i]
            p.miniPatternMatching=true;p.miniPatterns=nil;p.miniOrder=nil;p.miniStep=0;p.contentRevision=17
            let colors=p.miniColorCorals!
            var candidates:[(CoralPuzzle,[Int],Int,Int)]=[]
            for n in 1..<15 {
                p.miniCells=(0..<4).map { n & (1 << $0) != 0 }
                if p.matchesMiniTarget {continue}
                guard let route=p.solution() else {continue}
                var q=p;var match=0
                for (j,tap) in route.enumerated() {q.applyTap(at:tap);if q.miniMatched && match==0 {match=j+1}}
                guard q.isComplete,match>=2,route.count-match>=2,route.count<=p.baseTapLimit else {continue}
                candidates.append((p,route,match,n))
            }
            guard !candidates.isEmpty else {fatalError("No thoughtful pattern at \(p.level)")}
            // Rotate targets while preferring a short opening lesson and deeper later matches.
            let ordered=candidates.sorted { a,b in
                let desired=p.level<=154 ? 2:3
                let da=abs(a.2-desired),db=abs(b.2-desired)
                if da != db {return da<db}
                return ((a.3+p.level*7)%15) < ((b.3+p.level*7)%15)
            }
            let chosen=ordered[0]
            boards[i]=chosen.0
            if boards[i].pearlTarget != nil {boards[i].pearlTarget=chosen.1.count}
            audits.append(["level":p.level,"target":chosen.0.miniCells!,"corals":colors,"shortest":chosen.1.count,"matchedAfter":chosen.2,"route":chosen.1])
            print("\(p.level): target \(chosen.3), minimum \(chosen.1.count), match after \(chosen.2), route \(chosen.1)")
        }
        let enc=JSONEncoder();enc.outputFormatting=[.prettyPrinted,.sortedKeys]
        try enc.encode(boards).write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
        try JSONSerialization.data(withJSONObject:audits,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[3]))
    }
}
