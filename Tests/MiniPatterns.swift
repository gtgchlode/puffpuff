import Foundation
@main struct CheckMiniPatterns {
    @MainActor static func main() throws {
        func precondition(_ condition:@autoclosure()->Bool,line:UInt=#line) {
            if !condition() {print("Mini compatibility check failed at line \(line)");fflush(stdout);exit(1)}
        }
        let root=URL(fileURLWithPath:CommandLine.arguments[1]);let defaults=UserDefaults(suiteName:"mini-pattern-\(UUID())")!
        func equal<T:Encodable>(_ a:T,_ b:T)->Bool {let e=JSONEncoder();e.outputFormatting = .sortedKeys;return try! e.encode(a)==e.encode(b)}
        // Independent exhaustive graph search proves the two-stage solver is
        // optimal, including routes that must tap a coral on both sides of a match.
        var compared=0
        for variant in 0..<3 {
            var base=CoralPuzzle(level:150,size:3,cells:Array(repeating:true,count:9))
            base.miniPatternMatching=true;base.miniColorCorals=[0,2,6,8];base.tapLimit=100
            if variant==1 {base.currents=[4]}
            if variant==2 {base.linkedPairs=[[1,7]];base.cagedCorals=[4]}
            let taps=base.coralIndices.filter{!base.isCaged($0)}
            let effects=taps.map{ tap in base.affected(at:tap).reduce(0){$0 ^ (1 << $1)}}
            for target in 1..<15 {
                base.miniCells=(0..<4).map{ target & (1 << $0) != 0 }
                func matches(_ bits:Int)->Bool {base.miniColorCorals!.enumerated().allSatisfy{(bits & (1 << $0.element) != 0)==base.miniCells![$0.offset]}}
                var reverse=Array(repeating:[Int](),count:1024)
                for bits in 0..<512 {for matched in 0...1 {
                    if matched==0 && matches(bits) {continue}
                    let state=bits*2+matched
                    for effect in effects {
                        let next=bits ^ effect, done=matched==1 || matches(next)
                        reverse[next*2+(done ? 1:0)].append(state)
                    }
                }}
                var distance=Array(repeating:-1,count:1024),queue=[1023],head=0;distance[1023]=0
                while head<queue.count {let state=queue[head];head+=1;for prior in reverse[state] where distance[prior]<0 {distance[prior]=distance[state]+1;queue.append(prior)}}
                for bits in 0..<512 where !matches(bits) {
                    var p=base;p.cells=(0..<9).map{bits & (1 << $0) != 0};p.miniStep=0
                    let route=p.solution(), expected=distance[bits*2]
                    if route?.count != (expected<0 ? nil:expected) { print("Minimum mismatch: \(variant)/\(target)/\(bits): got \(String(describing:route)), expected \(expected)"); exit(1) }
                    if let route {for tap in route {precondition(p.playTap(at:tap))};precondition(p.isComplete)}
                    compared+=1
                }
            }
        }
        print("Independent exhaustive BFS: \(compared) starts/targets, ordinary/directional/linked/caged rules, exact two-stage shortest routes verified")
        let legacyURL=Bundle.main.bundleURL.appendingPathComponent("LegacyMiniLevels.json")
        let legacyBoards=try JSONDecoder().decode([CoralPuzzle].self,from:Data(contentsOf:legacyURL))
        func pattern(_ level:Int)->CoralPuzzle {legacyBoards.first{$0.level==level}!}
        let miniLevels=legacyBoards.map(\.level)
        for level in miniLevels {
            let initial=pattern(level)
            precondition(initial.usesMiniPattern && !initial.miniMatched && !initial.matchesMiniTarget && initial.nextMiniColor==nil)
            let route=initial.solution()!;var p=initial;var matchTap:Int?
            for tap in route {
                let was=p.miniMatched;precondition(p.playTap(at:tap))
                if !was && p.miniMatched {matchTap=tap;precondition(!p.canUndoTap(tap))}
            }
            precondition(p.isComplete && matchTap != nil && p.recordedFrames?.last?.miniStep==1)
            let frames=p.recordedFrames!;let matching=frames.firstIndex{$0.miniStep==1}!
            precondition(matching>=2 && matching<frames.count-1)
            precondition(frames[..<matching].allSatisfy{$0.miniStep==0})
            precondition(frames[matching...].allSatisfy{$0.miniStep==1})
            let practice=p.freePractice();precondition(practice.miniStep==0 && practice.cells==initial.cells && practice.miniCells==initial.miniCells)
            for i in initial.coralIndices where initial.canLight(i) {
                var light=initial;light.cells[i]=true;light.lighterCorals=[i];light.checkMiniMatch()
                guard let plan=light.solution() else {fatalError("Lighter stranded \(level)/\(i)")}
                for tap in plan {precondition(light.playTap(at:tap))};precondition(light.isComplete)
            }
            var future=initial;future.revealEnding(from:route.map{BloomMove(kind:.tap,index:$0)})
            var ending=future.futureTellerBoard!;precondition(ending.miniMatched)
            ending.applyTap(at:future.futureTellerFinalTap!);precondition(ending.isComplete)
        }
        print("All 32 authored patterns: live matching, latch/undo, recordings, free replay, safe lighters and Future Teller verified")
        for lesson in BloomStrategy.allCases + [.pattern] {
            for challenge in [false,true] {var p=lesson.puzzle(challenge:challenge);precondition(!p.isComplete);for tap in p.solution()! {precondition(p.playTap(at:tap))};precondition(p.isComplete && !p.rewarded)}
        }
        func store(_ name:String,_ puzzle:CoralPuzzle) throws -> (ReefStore,URL) {
            var saved=ReefProgress();saved.puzzle=puzzle;saved.puzzle.attemptStarted=true;saved.supplies.lighters=3;saved.hints=3;saved.glow=97
            // Compatibility fixtures are played attempts; an untouched board now adopts buds.
            if saved.puzzle.moves==0 && saved.puzzle.hasMiniBoard { _=saved.puzzle.playTap(at:saved.puzzle.solution()!.first!) }
            let dir=root.appendingPathComponent(name);try ReefSaveFile(defaults:defaults,directory:dir).write(saved)
            return (ReefStore(defaults:defaults,saveDirectory:dir),dir)
        }
        let (current,dir)=try store("match",pattern(150));let before=current.progress
        let off=current.puzzle.miniColorCorals!.enumerated().first{current.puzzle.miniCells![$0.offset]==false}!.element
        precondition(!current.lightCoral(off) && equal(current.progress,before))
        for tap in current.puzzle.solution()! {current.tapCoral(tap);if current.puzzle.miniMatched {break}}
        precondition(current.puzzle.miniMatched && !current.lastSaveFailed)
        let reloaded=ReefStore(defaults:defaults,saveDirectory:dir)
        precondition(!reloaded.isSaveBlocked && equal(current.puzzle,reloaded.puzzle))
        let preserved=try Data(contentsOf:dir.appendingPathComponent("progress.json"))
        for lesson in BloomStrategy.allCases + [.pattern] {var q=lesson.puzzle(challenge:true);for tap in q.solution()! {_=q.playTap(at:tap)}}
        let afterLessons=try Data(contentsOf:dir.appendingPathComponent("progress.json"));precondition(afterLessons==preserved)
        // A pre-update started sequence and its checkpoint remain exact, with no new reward.
        var legacy=pattern(150);legacy.miniPatternMatching=nil;legacy.miniCells=[false,true,false,true]
        legacy.miniPatterns=[[0,3],[1,2],[1],[3]];legacy.miniOrder=[3,1,0,2];legacy.miniStep=0;legacy.contentRevision=16
        _=legacy.playTap(at:8)
        let (old,oldDir)=try store("legacy",legacy)
        precondition(!old.isSaveBlocked && !old.puzzle.usesMiniPattern && old.puzzle.cells==legacy.cells && old.puzzle.miniStep==legacy.miniStep)
        precondition(old.progress.glow==97 && old.puzzle.recordedFrames != nil)
        let oldAgain=ReefStore(defaults:defaults,saveDirectory:oldDir);precondition(equal(old.puzzle,oldAgain.puzzle))
        var checkpointSave=ReefProgress();checkpointSave.version=33;checkpointSave.puzzle = .make(level:144)
        checkpointSave.puzzle.attemptStarted=true;checkpointSave.bloomResumePuzzle=legacy
        checkpointSave.bloomResumePuzzle?.attemptStarted=true;checkpointSave.glow=247;checkpointSave.completedBloomLevels=[143]
        let checkpointDir=root.appendingPathComponent("legacy-checkpoint")
        try ReefSaveFile(defaults:defaults,directory:checkpointDir).write(checkpointSave)
        let checkpoint=ReefStore(defaults:defaults,saveDirectory:checkpointDir)
        precondition(!checkpoint.isSaveBlocked && checkpoint.progress.version==36 && checkpoint.progress.glow==247)
        precondition(checkpoint.progress.bloomResumePuzzle?.usesMiniPattern==false && checkpoint.progress.bloomResumePuzzle?.cells==legacy.cells)
        precondition(checkpoint.progress.bloomResumePuzzle?.miniStep==legacy.miniStep && checkpoint.progress.completedBloomLevels==[143])
        var untouched=legacy;untouched.moves=0;untouched.countedMoves=nil;untouched.undoTap=nil;untouched.undoTapRefundable=nil
        untouched.recording=nil;untouched.miniStep=0;untouched.attemptStarted=false
        var waiting=ReefProgress();waiting.version=33;waiting.puzzle=untouched
        let waitingDir=root.appendingPathComponent("untouched")
        try ReefSaveFile(defaults:defaults,directory:waitingDir).write(waiting)
        let adopted=ReefStore(defaults:defaults,saveDirectory:waitingDir)
        precondition(!adopted.isSaveBlocked && adopted.puzzle.hasBuds && adopted.puzzle.cells==CoralPuzzle.make(level:150).cells)
        // Merely entering an old mini board does not trap the player in the old rule.
        waiting.puzzle.attemptStarted=true;waiting.glow=654;waiting.hints=5
        let enteredDir=root.appendingPathComponent("entered-untouched")
        try ReefSaveFile(defaults:defaults,directory:enteredDir).write(waiting)
        let entered=ReefStore(defaults:defaults,saveDirectory:enteredDir)
        precondition(!entered.isSaveBlocked && entered.puzzle.hasBuds && entered.puzzle.moves==0)
        precondition(entered.puzzle.attemptStarted==true && entered.progress.glow==654 && entered.progress.hints==5)
        // A purchased hint is real investment even before a first tap.
        waiting.puzzle.revealedHint=waiting.puzzle.solution()!.first!
        let paidDir=root.appendingPathComponent("paid-untouched")
        try ReefSaveFile(defaults:defaults,directory:paidDir).write(waiting)
        let paid=ReefStore(defaults:defaults,saveDirectory:paidDir)
        precondition(!paid.isSaveBlocked && paid.puzzle.hasMiniBoard && !paid.puzzle.hasBuds)
        precondition(paid.puzzle.revealedHint==waiting.puzzle.revealedHint && paid.puzzle.cells==waiting.puzzle.cells)
        // Save failure at the checkpoint rolls back match and tap atomically.
        let (blocked,blockedDir)=try store("rollback",pattern(150))
        blocked.tapCoral(blocked.puzzle.solution()!.first!)
        let frozen=blocked.progress
        try FileManager.default.moveItem(at:blockedDir.appendingPathComponent("progress.json"),to:blockedDir.appendingPathComponent("preserved.json"))
        try FileManager.default.createDirectory(at:blockedDir.appendingPathComponent("progress.json"),withIntermediateDirectories:true)
        blocked.tapCoral(blocked.puzzle.solution()!.first!)
        precondition(equal(blocked.progress,frozen))
        print("Lesson unlocks and isolation, match relaunch, legacy attempts and checkpoint save rollback verified")
    }
}
