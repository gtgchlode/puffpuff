import Foundation
struct Random:RandomNumberGenerator { var n:UInt64=91023;mutating func next()->UInt64{n=n &* 6364136223846793005 &+ 1442695040888963407;return n}}
@main struct Author {
 static func main() throws {
 let input=URL(fileURLWithPath:CommandLine.arguments[1]);var boards=try JSONDecoder().decode([CoralPuzzle].self,from:Data(contentsOf:input))
 var audits:[[String:Any]]=[];var random=Random();var signatures=Set<String>()
 for i in boards.indices where boards[i].hasMiniBoard || boards[i].hasBuds {
 var p=boards[i];let oldColors=p.miniColorCorals ?? p.budCorals ?? []
 p.miniCells=nil;p.miniColorCorals=nil;p.miniPatternMatching=nil;p.miniOrder=nil;p.miniPatterns=nil;p.miniStep=nil
 p.budCorals=nil;p.openedBuds=[];p.contentRevision=18;p.feature = p.feature == "mini" ? "bud":p.feature
 let occupied=Set(p.currents+p.stars+(p.verticals ?? [])+(p.rowCorals ?? [])+(p.columnCorals ?? [])+(p.burstCorals ?? [])+(p.linkedPairs ?? []).flatMap{$0}+(p.cagedCorals ?? []))
 let eligible=p.coralIndices.filter{!occupied.contains($0) && p.budNeighbors(at:$0).count>=2}
 let count=p.level<=151 ? 1:([200,220,237,240,247].contains(p.level) ? 3:2)
 var best:(CoralPuzzle,[Int],[Int],Int)?
 var used=Set<[Int]>()
 for trial in 0..<(count==3 ? 1000:240) {
 var candidate=p
 let buds=Array(eligible.shuffled(using:&random).prefix(count)).sorted()
 if trial < 20 && !used.insert(buds).inserted {continue}
 candidate.budCorals=buds
 if (trial>=20 && p.level<=154) || trial>=80 {
   candidate.cells=Array(repeating:true,count:p.cells.count)
   for tap in candidate.coralIndices.shuffled(using:&random).prefix(p.level<=151 ? 3:p.level<=154 ? 4:6) {candidate.pulse(at:tap)}
 }
 let signature="\(candidate.cells):\(buds)"
 if signatures.contains(signature) {continue}
 if buds.contains(where:{candidate.canOpenBud(at:$0)}) {continue}
 guard let route=candidate.solution(),route.count>=4,route.count<=min(15,p.baseTapLimit) else {continue}
 let adjacentRepeats=zip(route,route.dropFirst()).filter{$0==$1}.count
 var q=candidate,opening:[Int]=[]
 for (j,tap) in route.enumerated() {if q.canOpenBud(at:tap){opening.append(j+1)};q.applyTap(at:tap)}
 guard q.isComplete,opening.count==count,opening[0]>=2,opening.last!<route.count else {continue}
 var reverse=candidate
 for tap in route.reversed(){reverse.applyTap(at:tap)}
 guard !reverse.isComplete else {continue}
 let interference=buds.contains { a in buds.contains { b in a != b && !Set(candidate.affected(at:a)).isDisjoint(with:candidate.budNeighbors(at:b)) } }
 let plain=CoralPuzzle.solve(candidate.cells.indices.map{candidate.isCoral($0) ? candidate.cells[$0]:true},size:p.size,affected:{candidate.affected(at:$0)})!.count
 let extra=route.count-plain
 let target=p.level<=151 ? 5:(p.level<=154 ? 7:10)
 let score=adjacentRepeats*18+abs(route.count-target)*3+extra*4+(count>1 && !interference ? 40:0)+(route.count-opening.last!<2 ? 8:0)
 if best==nil || score<best!.3 {best=(candidate,route,opening,score)}
 }
 guard let best else {fatalError("No candidate \(p.level), eligible \(eligible), old \(oldColors)")}
 boards[i]=best.0
 signatures.insert("\(best.0.cells):\(best.0.budCorals!)")
 if p.pearlTarget != nil {boards[i].pearlTarget=best.1.count}
 audits.append(["level":p.level,"buds":best.0.budCorals!,"shortest":best.1.count,"opensAfter":best.2,"route":best.1])
 print("\(p.level): buds \(best.0.budCorals!), \(best.1.count) taps, openings \(best.2), route \(best.1)");fflush(stdout)
 }
 let enc=JSONEncoder();enc.outputFormatting=[.prettyPrinted,.sortedKeys]
 try enc.encode(boards).write(to:URL(fileURLWithPath:CommandLine.arguments[2]))
 try JSONSerialization.data(withJSONObject:audits,options:[.prettyPrinted,.sortedKeys]).write(to:URL(fileURLWithPath:CommandLine.arguments[3]))
 }
}
