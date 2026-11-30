import Foundation
@main struct CheckBudCorals {
 @MainActor static func main() throws {
 func check(_ ok:@autoclosure()->Bool,_ message:String="",line:UInt=#line){if !ok(){print("Bud check failed \(line): \(message)");fflush(stdout);exit(1)}}
 func equal<T:Encodable>(_ a:T,_ b:T)->Bool{let e=JSONEncoder();e.outputFormatting = .sortedKeys;return try! e.encode(a)==e.encode(b)}
 var compared=0
 // Independent full state graph, including adjacent buds, arrows, links,
 // cages, missing neighbors and held-on lighters; not the parity search.
 for variant in 0..<5 {
 var base=CoralPuzzle(level:150,size:3,cells:Array(repeating:true,count:9));base.tapLimit=200
 base.budCorals = variant==0 ? [4]:variant==4 ? [0,1,4]:[0,1]
 if variant==1 {base.currents=[7]}
 if variant==2 {base.linkedPairs=[[2,8]];base.cagedCorals=[4]}
 if variant==3 {base.stones=[3];base.gaps=[8]}
 if variant==4 {base.lighterCorals=[8]}
 let buds=base.budCorals!,states=1 << buds.count,taps=base.coralIndices.filter{!base.isCaged($0)}
 let validBits=(0..<512).filter { bits in (base.stones+(base.gaps ?? [])+(base.lighterCorals ?? [])).allSatisfy{bits & (1 << $0) != 0} }
 var reverse=Array(repeating:[Int](),count:512*states)
 for bits in validBits {for opened in 0..<states {for tap in taps {
 let neighbors=[(-1,0),(1,0),(0,-1),(0,1)].compactMap { dr,dc -> Int? in
  let r=tap/3+dr,c=tap%3+dc;return (0..<3).contains(r) && (0..<3).contains(c) && base.isCoral(r*3+c) ? r*3+c:nil
 }
 var nextOpen=opened
 if let bud=buds.firstIndex(of:tap),neighbors.allSatisfy({bits & (1 << $0) != 0}) {nextOpen |= 1 << bud}
 let nextBits=base.affected(at:tap).reduce(bits){$0 ^ (1 << $1)}
 reverse[nextBits*states+nextOpen].append(bits*states+opened)
 }}}
 var distance=Array(repeating:-1,count:reverse.count),queue=[512*states-1],head=0;distance[queue[0]]=0
 while head<queue.count {let at=queue[head];head+=1;for previous in reverse[at] where distance[previous]<0 {distance[previous]=distance[at]+1;queue.append(previous)}}
 for bits in validBits {for opened in 0..<states {
 var p=base;p.cells=(0..<9).map{bits & (1 << $0) != 0};p.openedBuds=buds.enumerated().filter{opened & (1 << $0.offset) != 0}.map(\.element)
 let route=p.solution(),expected=distance[bits*states+opened]
 check(route?.count == (expected<0 ? nil:expected),"variant \(variant), lights \(bits), open \(opened): \(String(describing:route)), expected \(expected)")
 if let route {for tap in route {check(p.playTap(at:tap))};check(p.isComplete)}
 compared+=1
 }}
 }
 print("Independent BFS: \(compared) states agree with exact order-aware hints");fflush(stdout)
 let expected=[150,151,152,153,154,155,156,157,158,159,160,196,197,198,199,200,207,210,213,216,217,218,220,226,229,232,236,237,238,240,244,247]
 check((1...250).filter{CoralPuzzle.make(level:$0).hasBuds}==expected)
 check((1...250).allSatisfy{!CoralPuzzle.make(level:$0).hasMiniBoard})
 for level in expected {
 let initial=CoralPuzzle.make(level:level);let route=initial.solution()!;var p=initial
 check(route.count<=p.baseTapLimit && !(p.budCorals ?? []).contains(where:{p.canOpenBud(at:$0)}))
 var openings:[Int]=[]
 for tap in route {let opening=p.canOpenBud(at:tap);check(p.playTap(at:tap));if opening {openings.append(p.moves);check(!p.canUndoTap(tap))}}
 check(p.isComplete && openings.count==initial.budCorals!.count && openings.first!>=2 && openings.last!<p.moves)
 check(p.recordedFrames?.last?.openedBuds==p.openedBuds)
 check(p.freePractice().cells==initial.cells && (p.freePractice().openedBuds ?? []).isEmpty)
 var reverse=initial;for tap in route.reversed(){reverse.applyTap(at:tap)};check(!reverse.isComplete)
 var future=initial;future.revealEnding(from:route.map{.init(kind:.tap,index:$0)})
 var ending=future.futureTellerBoard!;check(ending.budsOpen);ending.applyTap(at:future.futureTellerFinalTap!);check(ending.isComplete)
 for index in initial.coralIndices where initial.canLight(index) {
 var lit=initial;lit.cells[index]=true;lit.lighterCorals=[index];lit.tapLimit=200
 check(!lit.budsOpen);let solution=lit.solution();check(solution != nil,"Lighter \(level)/\(index)")
 for tap in solution! {check(lit.playTap(at:tap))};check(lit.isComplete)
 }
 var wandering=initial;wandering.tapLimit=200
 for i in 0..<12 where !wandering.isComplete {_=wandering.playTap(at:wandering.coralIndices[(i*7+3)%wandering.coralCount])}
 for tap in wandering.solution()! {check(wandering.playTap(at:tap))};check(wandering.isComplete)
 }
 print("32 authored bud reefs: order matters; all routes, arbitrary play, lighters, recordings and Future Teller pass");fflush(stdout)
 var reversal=CoralPuzzle(level:150,size:3,cells:Array(repeating:true,count:9));reversal.budCorals=[4];reversal.openedBuds=[]
 reversal.pulse(at:4)
 check(reversal.playTap(at:4) && !reversal.isBudOpen(4))
 check(!reversal.canUndoTap(4) && reversal.playTap(at:4) && reversal.isBudOpen(4) && reversal.spentTaps==2)
 check(!reversal.canUndoTap(4));let opened=reversal.openedBuds
 check(reversal.playTap(at:4) && reversal.openedBuds==opened && reversal.spentTaps==3)
 var zero=CoralPuzzle.make(level:150);zero.countedMoves=zero.allowedTaps;zero.moves=zero.allowedTaps
 check(!zero.canTap(0) && !zero.canUndoTap(0))
 var held=CoralPuzzle(level:150,size:3,cells:Array(repeating:true,count:9))
 held.budCorals=[4];held.openedBuds=[];held.lighterCorals=Array(0..<9)
 check(!held.isComplete && held.solution()==[4])
 held.revealEnding(from:[.init(kind:.tap,index:4)])
 var heldEnding=held.futureTellerBoard!;check(!heldEnding.isComplete)
 check(heldEnding.playTap(at:4) && heldEnding.isComplete)
 check(held.playTap(at:4) && held.isComplete)
 let root=URL(fileURLWithPath:CommandLine.arguments[1]),defaults=UserDefaults(suiteName:"bud-tests-\(UUID())")!
 var save=ReefProgress();save.puzzle = .make(level:156);save.puzzle.attemptStarted=true
 save.glow=654;save.hints=5;save.completedBloomLevels=[100,149];save.futureTellers=2;save.supplies.lighters=3
 let dir=root.appendingPathComponent("persistence");try ReefSaveFile(defaults:defaults,directory:dir).write(save)
 let store=ReefStore(defaults:defaults,saveDirectory:dir);check(!store.isSaveBlocked)
 for tap in store.puzzle.solution()! {store.tapCoral(tap);if !(store.puzzle.openedBuds ?? []).isEmpty {break}}
 check(!store.lastSaveFailed && !(store.puzzle.openedBuds ?? []).isEmpty)
 let reloaded=ReefStore(defaults:defaults,saveDirectory:dir);check(equal(reloaded.puzzle,store.puzzle) && reloaded.progress.glow==654)
 check(reloaded.showHint() && reloaded.progress.hints==4);check(reloaded.showHint() && reloaded.progress.hints==4)
 let frozen=reloaded.progress
 try FileManager.default.moveItem(at:dir.appendingPathComponent("progress.json"),to:dir.appendingPathComponent("preserved.json"))
 try FileManager.default.createDirectory(at:dir.appendingPathComponent("progress.json"),withIntermediateDirectories:true)
 reloaded.tapCoral(reloaded.puzzle.solution()!.first!);check(equal(reloaded.progress,frozen))
 // Validate optional fields, unique membership, physical placements and legacy saves.
 for invalid in 0..<4 {
 var bad=save
 switch invalid {case 0:bad.puzzle.openedBuds=[24];case 1:bad.puzzle.budCorals=[0,0];case 2:bad.puzzle.budCorals=[6];default:bad.puzzle.openedBuds=[14,14]}
 do {try ReefSaveFile(defaults:defaults,directory:root.appendingPathComponent("bad-\(invalid)")).write(bad);fatalError("Accepted invalid buds")}
 catch { }
 }
 var old=ReefProgress();old.version=35;old.puzzle = .make(level:145);old.puzzle.attemptStarted=true;old.glow=654
 let oldDir=root.appendingPathComponent("old");try ReefSaveFile(defaults:defaults,directory:oldDir).write(old)
 let migrated=ReefStore(defaults:defaults,saveDirectory:oldDir)
 check(!migrated.isSaveBlocked && migrated.progress.version==36 && equal(migrated.puzzle,old.puzzle) && migrated.progress.glow==654)
 print("Opening versus undo, zero taps, save/reload, hints, rollback, validation and version-35 preservation pass")
 }
}
