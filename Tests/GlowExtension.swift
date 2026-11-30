import Foundation

@main struct CheckGlowExtension {
    @MainActor static func main() throws {
        func precondition(_ condition: @autoclosure () -> Bool, _ message: String = "", line: UInt = #line) {
            if !condition() {
                print("GlowExtension check failed at line \(line): \(message)"); fflush(stdout); exit(1)
            }
        }
        let root=URL(fileURLWithPath:CommandLine.arguments[1])
        let defaults=UserDefaults(suiteName:"puffpuff-extension-\(UUID())")!
        let encoder=JSONEncoder(); encoder.outputFormatting = .sortedKeys
        func equal<T:Encodable>(_ a:T,_ b:T)->Bool {try! encoder.encode(a)==encoder.encode(b)}
        func apply(_ action:BloomMove,to p:inout CoralPuzzle) {
            switch action.kind {
            case .tap:precondition(p.playTap(at:action.index))
            case .cover:precondition(p.moveCover(to:action.index))
            case .lighter:fatalError("Authored solutions cannot require inventory")
            }
        }
        func finish(_ store:ReefStore) {
            for action in store.puzzle.solutionActions()! {
                if action.kind == .cover {precondition(store.moveCover(to:action.index))}
                else {store.tapCoral(action.index)}
            }
            precondition(store.isComplete && store.puzzle.rewarded && !store.lastSaveFailed)
        }
        func fixture(_ name:String,level:Int=201) throws -> (ReefStore,URL) {
            var p=ReefProgress();p.puzzle = .make(level:level);p.puzzle.attemptStarted=true
            p.hints=4;p.glow=987;p.completedBloomLevels=[50];p.futureTellers=3;p.supplies.lighters=4
            let dir=root.appendingPathComponent(name)
            try ReefSaveFile(defaults:defaults,directory:dir).write(p)
            return (ReefStore(defaults:defaults,saveDirectory:dir),dir)
        }
        let miniLevels=[207,210,213,216,217,218,220,226,229,232,236,237,238,240,244,247]
        precondition((201...250).filter{CoralPuzzle.make(level:$0).hasBuds} == miniLevels)
        precondition((186...200).allSatisfy{!CoralPuzzle.make(level:$0).hasCover})
        precondition(CoralPuzzle.make(level:250).size==6 && CoralPuzzle.make(level:250).isSpecialLevel)
        for level in 1...250 {
            var p=CoralPuzzle.make(level:level)
            let initial=p
            guard let actions=p.solutionActions() else {fatalError("Unsolvable \(level)")}
            let taps=actions.filter{$0.kind == .tap}.count
            precondition(taps>0 && taps<=p.allowedTaps)
            for action in actions {apply(action,to:&p)}
            precondition(p.isComplete && p.recordedFrames != nil)
            precondition(p.recordedFrames?.first?.cells==initial.cells)
            precondition(p.recordedFrames?.first?.coverCoral==initial.coverCoral)
            precondition(p.recordedFrames?.last?.coverCoral==p.coverCoral)
            if level>=186 {
                let expected=level<200 ? 42:max(30,40-((level-200)/10)*2)
                precondition(initial.baseTapLimit==expected)
            }
            if initial.hasCover {
                var noCover=initial;noCover.coverCoral=nil
                if level != 202 {precondition(noCover.solution()==nil,"Cover must matter at \(level)")}
                else {
                    precondition(initial.coralIndices.allSatisfy{!initial.cells[$0]})
                    for cover in initial.coralIndices {
                        var fixed=initial;fixed.coverCoral=cover
                        let targets=fixed.cells.indices.map{fixed.isCoral($0) ? fixed.cells[$0]:true}
                        precondition(CoralPuzzle.solve(targets,size:fixed.size,affected:{fixed.affected(at:$0)})==nil)
                    }
                }
                // Every coral tap has exactly its original ripple minus the held coral.
                for cover in initial.coralIndices {
                    var held=initial;held.coverCoral=cover
                    for tap in held.coralIndices where !held.isCaged(tap) {
                        precondition(Set(held.affected(at:tap))==Set(noCover.affected(at:tap)).subtracting([cover]))
                        let old=held.cells[cover];var played=held;played.pulse(at:tap)
                        precondition(played.cells[cover]==old)
                    }
                }
                var practice=p.freePractice()
                precondition(equal(practice.cells,initial.cells) && practice.coverCoral==initial.coverCoral)
                for action in practice.solutionActions()! {apply(action,to:&practice)}
                precondition(practice.isComplete && !practice.rewarded && practice.recordedFrames != nil)
                // Mistakes and lighters must never leave a valid cover board unsolvable.
                var altered=initial
                for tap in altered.coralIndices.prefix(4) {
                    if !altered.isComplete {_ = altered.playTap(at:tap)}
                }
                if !altered.isComplete,let light=altered.coralIndices.first(where:{!altered.cells[$0] && !altered.isCovered($0)}) {
                    altered.cells[light]=true;altered.lighterCorals=[light];altered.recording=nil
                    precondition(altered.solutionActions() != nil)
                }
            }
        }
        print("250 boards solved; exact bud mix, tap taper, cover necessity, all pulses, mistakes, lighters and playback verified")

        let (hinted,dir)=try fixture("hint",level:204)
        // Reach an actual state where the next minimum solution needs a move.
        while let next=hinted.puzzle.solutionActions()?.first, next.kind == .tap {hinted.tapCoral(next.index)}
        let before=hinted.progress
        precondition(hinted.showHint() && hinted.progress.hints==3)
        precondition(hinted.puzzle.revealedCover != nil)
        let firstHint=hinted.puzzle.revealedHint
        let reload=ReefStore(defaults:defaults,saveDirectory:dir)
        precondition(!reload.isSaveBlocked && equal(reload.puzzle,hinted.puzzle))
        precondition(reload.showHint() && reload.progress.hints==3)
        let to=reload.puzzle.revealedCover!
        let cells=reload.puzzle.cells, moves=reload.puzzle.moves, counted=reload.puzzle.spentTaps
        precondition(reload.moveCover(to:to))
        precondition(reload.puzzle.cells==cells && reload.puzzle.moves==moves && reload.puzzle.spentTaps==counted)
        precondition(reload.puzzle.revealedCover==nil && reload.puzzle.revealedHint==firstHint && reload.hint==firstHint)
        precondition(reload.progress.glow==before.glow && equal(reload.progress.supplies,before.supplies))
        reload.tapCoral(firstHint!)
        precondition(reload.puzzle.canUndoTap(firstHint!))
        let newCover=reload.puzzle.coralIndices.first(where:{$0 != reload.puzzle.coverCoral})!
        precondition(reload.moveCover(to:newCover) && !reload.puzzle.canUndoTap(firstHint!))
        let persisted=ReefStore(defaults:defaults,saveDirectory:dir)
        precondition(!persisted.isSaveBlocked && equal(persisted.puzzle,reload.puzzle))
        finish(persisted)
        persisted.nextPuzzle();precondition(persisted.puzzle.level==205)
        print("One hint covers placement and tap; moves are free, persisted and recorded; changing cover closes the previous undo")

        let (future,_)=try fixture("future",level:223)
        precondition(future.showFutureTeller() && future.progress.futureTellers==2)
        let target=future.puzzle.futureTellerBoard!
        var winningTarget=target;winningTarget.applyTap(at:future.puzzle.futureTellerFinalTap!)
        precondition(winningTarget.isComplete)
        let plan=future.puzzle.solutionActions()!
        for action in plan.dropLast() {
            if action.kind == .cover {precondition(future.moveCover(to:action.index))}
            else {future.tapCoral(action.index)}
        }
        precondition(future.puzzle.cells==target.cells && future.puzzle.coverCoral==target.coverCoral)
        precondition(future.showFutureTeller() && future.progress.futureTellers==2)
        future.tapCoral(plan.last!.index)
        precondition(future.isComplete && future.puzzle.futureTellerFinalTap==nil && future.puzzle.futureTellerCoverCoral==nil)

        let (failure,failedDir)=try fixture("rollback")
        let old=failure.progress
        try FileManager.default.moveItem(at:failedDir,to:failedDir.appendingPathExtension("retained"))
        try Data("Blocked write fixture".utf8).write(to:failedDir)
        let destination=failure.puzzle.coralIndices.first(where:{$0 != failure.puzzle.coverCoral})!
        precondition(!failure.moveCover(to:destination) && equal(failure.progress,old))
        precondition(failure.showHint() && equal(failure.progress,old))
        precondition(!failure.showFutureTeller() && equal(failure.progress,old))
        print("Cover-aware Future Teller, win cleanup and failed-save rollback verified")

        let (restart,restartDir)=try fixture("restart",level:202)
        let original=restart.puzzle
        if let action=restart.puzzle.solutionActions()?.first {if action.kind == .cover {_ = restart.moveCover(to:action.index)} else {restart.tapCoral(action.index)}}
        precondition(restart.restartPuzzle())
        precondition(restart.puzzle.coverCoral==original.coverCoral && restart.puzzle.cells==original.cells)
        let destination2=restart.puzzle.coralIndices.first(where:{$0 != restart.puzzle.coverCoral})!
        _ = restart.moveCover(to:destination2)
        precondition(!restart.restartPuzzle()) // Free cover moves do not unlock repeated restarts.
        let restartReload=ReefStore(defaults:defaults,saveDirectory:restartDir)
        precondition(!restartReload.isSaveBlocked && restartReload.puzzle.restartLockedUntilMove==true)

        var legacy=ReefProgress();legacy.version=32;legacy.puzzle = .make(level:185)
        for action in legacy.puzzle.solutionActions()! {apply(action,to:&legacy.puzzle)}
        legacy.puzzle.attemptStarted=true;legacy.puzzle.rewarded=true;legacy.completedBloomLevels=Set(1...185)
        legacy.bloomChapterComplete=true;legacy.glow=912;legacy.hints=44
        let legacyDir=root.appendingPathComponent("old-cap")
        try ReefSaveFile(defaults:defaults,directory:legacyDir).write(legacy)
        let migrated=ReefStore(defaults:defaults,saveDirectory:legacyDir)
        precondition(!migrated.isSaveBlocked && migrated.progress.version==36 && !migrated.progress.bloomChapterComplete)
        precondition(equal(migrated.puzzle,legacy.puzzle) && migrated.progress.glow==912 && migrated.progress.hints==44)
        migrated.nextPuzzle();precondition(migrated.puzzle.level==186)
        let (end,_)=try fixture("end",level:250)
        finish(end);precondition(end.progress.bloomChapterComplete)
        end.nextPuzzle();precondition(end.puzzle.level==250)
        precondition(!end.startDebugLevel(251))
        print("Restart, old-cap migration, preserved progress and the level-250 finish verified")

        for bad in [-1,25,0] {
            var invalid=ReefProgress();invalid.puzzle = .make(level:201);invalid.puzzle.coverCoral=bad
            do {try ReefSaveFile(defaults:defaults,directory:root.appendingPathComponent("invalid")).write(invalid);fatalError("Accepted invalid cover")}
            catch ReefSaveError.invalidData {}
        }
        var limited=CoralPuzzle.make(level:202);limited.tapLimit=1
        precondition(limited.playTap(at:limited.coralIndices[0]) && limited.isOutOfTaps)
        precondition(!limited.canUndoTap(limited.coralIndices[0]))
        precondition(!limited.moveCover(to:limited.coralIndices.first(where:{$0 != limited.coverCoral})!))
        print("Invalid-cover saves and zero-tap interaction boundaries verified")
    }
}
