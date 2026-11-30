import Foundation
@main struct CheckGlowSchool {
    @MainActor static func main() throws {
        func verify(_ board: CoralPuzzle) {
            guard let steps=BloomRowChase.teachingSteps(for:board) else {fatalError("Missing row plan")}
            var p=board;p.tapLimit=200
            for step in steps {precondition(p.playTap(at:step.tap))}
            precondition(p.isComplete)
        }
        // Exhaust every 3x3 light state with actual playTap, including bottom corrections.
        for mask in 0..<512 {
            var p=CoralPuzzle(level:1,size:3,cells:(0..<9).map{mask & (1 << $0) != 0})
            p.tapLimit=100;verify(p)
        }
        precondition(BloomRowChase.endings(size:3).count==7)
        precondition(BloomRowChase.endings(size:4).isEmpty)
        precondition(BloomRowChase.endings(size:5).count==7)
        // Regression references are size-specific, with columns counted from the left.
        let three=Dictionary(uniqueKeysWithValues:BloomRowChase.endings(size:3).map{($0.darkMask,$0.topColumns)})
        precondition(three[3]==[2] && three[5]==[0,2] && three[2]==[0,1,2])
        let five=Dictionary(uniqueKeysWithValues:BloomRowChase.endings(size:5).map{($0.darkMask,$0.topColumns)})
        precondition(five[7]==[1] && five[17]==[0,1] && five[21]==nil)
        for size in [3,5] {for ending in BloomRowChase.endings(size:size) {
            var p=CoralPuzzle(level:1,size:size,cells:Array(repeating:true,count:size*size))
            for col in 0..<size where ending.darkMask & (1 << col) != 0 {p.cells[(size-1)*size+col]=false}
            verify(p)
        }}
        // Broader, legally scrambled 4x4/5x5 boards verify chasing followed by correction.
        for size in [4,5] {for seed in 1...128 {
            var p=CoralPuzzle(level:1,size:size,cells:Array(repeating:true,count:size*size))
            for tap in 0..<(size*size) where ((tap*73+seed*17) % 13)<5 {p.pulse(at:tap)}
            verify(p)
        }}
        var special=CoralPuzzle.make(level:150)
        precondition(!BloomRowChase.supports(special))
        special=CoralPuzzle(level:1,size:3,cells:Array(repeating:true,count:9));special.currents=[4]
        precondition(BloomRowChase.teachingSteps(for:special)==nil)
        special.currents=[];special.stones=[4];precondition(!BloomRowChase.supports(special))
        for lesson in BloomStrategy.allCases {
            var p=lesson.puzzle(challenge:false)
            for step in lesson.teachingSteps() {precondition(p.playTap(at:step.tap))}
            precondition(p.isComplete && !p.rewarded)
            p=lesson.puzzle(challenge:true)
            if lesson.teachesRows {verify(p)} else {for tap in p.solution()! {precondition(p.playTap(at:tap))};precondition(p.isComplete)}
        }
        for lesson in [BloomStrategy.bottom, .fiveWide] {
            var seen = Set<Int>()
            for variant in 0..<7 { let p=lesson.puzzle(challenge:true,variation:variant);seen.insert(BloomRowChase.bottomMask(p));verify(p) }
            precondition(seen.count==7)
        }
        precondition(ReefCove.schools.count==2 && ReefCove.school(in:"lower")?.title=="Glow school")
        precondition(ReefCove.school(in:"w2-shell-shelf")?.title=="Shell library" && ReefCove.school(forWorld:3)==nil)
        precondition(ReefCove.school(in:"start")==nil && ReefCove.school(in:"w2-entry")==nil)
        for school in ReefCove.schools {
            precondition(FirstReef.destinations.contains{$0.id==school.area})
            var state=FirstReefProgress();state.completed=true
            let exits=FirstReef.neighbors(school.area,state:state).map(FirstReef.node)
            for (w,h) in [(320.0,480.0),(393,650),(520,720)] {
                let entrance=ReefCove.schoolPoint(width:w,height:h)
                let positions=ReefCove.exitLayout(from:school.area,exits:exits,width:w,height:h)
                precondition(positions.count==exits.count)
                for p in positions.values {precondition(abs(p.x-entrance.x)>=min(52,w*0.125)+66 || abs(p.y-entrance.y)>=82)}
            }
        }

        // Discovery is an explicit, free cove interaction, never a campaign-level unlock.
        let root=URL(fileURLWithPath:CommandLine.arguments[1])
        let defaults=UserDefaults(suiteName:"glow-school-\(UUID())")!
        func equal<T:Encodable>(_ a:T,_ b:T)->Bool {
            let encoder=JSONEncoder();encoder.outputFormatting = .sortedKeys
            return try! encoder.encode(a)==encoder.encode(b)
        }
        func fixture(_ saved:ReefProgress,_ name:String)throws->ReefStore {
            let dir=root.appendingPathComponent(name)
            try ReefSaveFile(defaults:defaults,directory:dir).write(saved)
            return ReefStore(defaults:defaults,saveDirectory:dir)
        }
        let school=ReefCove.school(forWorld:1)!,library=ReefCove.school(forWorld:2)!
        var seed=ReefProgress();seed.glow=46;seed.completedBloomLevels=Set(1...250)
        let route=try fixture(seed,"route")
        precondition(BloomStrategy.allCases.allSatisfy{!$0.isUnlocked(in:route.progress.firstReef)})
        let fresh=route.progress
        precondition(!route.discoverSchool(1) && !route.discoverSchool(2) && !route.discoverSchool(3))
        precondition(equal(route.progress,fresh))
        func openPassage() {
            let object=ReefCove.objects(in:route.progress.firstReef.location!).first{$0.find == .passage}!
            precondition(route.uncoverCove(object.id) != nil)
        }
        openPassage();precondition(route.visitFirstReef("south") != nil)
        openPassage();precondition(route.visitFirstReef("hint-shell") != nil)
        openPassage();precondition(route.visitFirstReef("lower") != nil)
        precondition(route.progress.glow==0, "School route should cost 46 Lumes, about 15 wins")
        precondition(!school.isDiscovered(in:route.progress.firstReef))
        let arrived=route.progress
        precondition(route.discoverSchool(1))
        var expected=arrived;expected.firstReef.discoveredSchools=[1];expected.savedAt=route.progress.savedAt
        precondition(equal(expected,route.progress),"Discovery must change no rewards, puzzle, clearances or inventory")
        precondition(school.isDiscovered(in:route.progress.firstReef) && !library.isDiscovered(in:route.progress.firstReef))
        precondition(BloomStrategy.allCases.allSatisfy{$0.isUnlocked(in:route.progress.firstReef)==($0.schoolWorld==1)})
        let found=route.progress
        precondition(route.discoverSchool(1) && equal(found,route.progress))
        precondition(route.visitFirstReef("hint-shell") != nil)
        let reloaded=ReefStore(defaults:defaults,saveDirectory:root.appendingPathComponent("route"))
        precondition(!reloaded.isSaveBlocked && school.isDiscovered(in:reloaded.progress.firstReef))
        precondition(reloaded.progress.firstReef.location=="hint-shell" && !reloaded.discoverSchool(1))

        // A version-34 save at the new school location gains no discovery until entered.
        var legacy=arrived;legacy.version=34;legacy.firstReef.discoveredSchools=nil
        let old=try fixture(legacy,"legacy-v34")
        precondition(!old.isSaveBlocked && old.progress.version==36 && old.progress.firstReef.discoveredSchools==nil)
        precondition(old.progress.firstReef.visited==legacy.firstReef.visited && old.progress.firstReef.coveSearches==legacy.firstReef.coveSearches)
        precondition(old.progress.firstReef.location==legacy.firstReef.location && old.progress.firstReef.position==legacy.firstReef.position)
        precondition(old.progress.firstReef.food==legacy.firstReef.food && old.progress.firstReef.treasures==legacy.firstReef.treasures)
        precondition(old.progress.firstReef.cleared==legacy.firstReef.cleared && equal(old.progress.firstReef.clearingRewards,legacy.firstReef.clearingRewards))
        precondition(equal(old.puzzle,legacy.puzzle))
        precondition(old.progress.glow==legacy.glow && equal(old.progress.supplies,legacy.supplies))
        precondition(old.progress.completedBloomLevels==legacy.completedBloomLevels && old.discoverSchool(1))

        // Library discovery is separate and remains in World 2, beyond its entrance.
        var world2=ReefProgress();world2.glow=16
        world2.firstReef.food=Set(FirstReef.food.map(\.id));world2.firstReef.completed=true
        world2.firstReef.bubbaRescued=true;world2.firstReef.nextWorldUnlocked=true
        world2.firstReef.coveSearches=["home:2"]
        world2.firstReef.visited=["start","home","w2-entry"]
        world2.firstReef.location="w2-entry";world2.firstReef.position=FirstReef.node("w2-entry").point
        let second=try fixture(world2,"library")
        precondition(!second.isSaveBlocked && !second.discoverSchool(2))
        let passage=ReefCove.objects(in:"w2-entry").first{$0.find == .passage}!
        precondition(second.uncoverCove(passage.id) != nil && second.visitFirstReef("w2-shell-shelf") != nil)
        precondition(!library.isDiscovered(in:second.progress.firstReef) && second.progress.glow==0)
        let libraryBefore=second.progress
        precondition(second.discoverSchool(2))
        var libraryExpected=libraryBefore;libraryExpected.firstReef.discoveredSchools=[2];libraryExpected.savedAt=second.progress.savedAt
        precondition(equal(libraryExpected,second.progress))
        precondition(BloomStrategy.allCases.allSatisfy{$0.isUnlocked(in:second.progress.firstReef)==($0.schoolWorld==2)})
        let libraryReload=ReefStore(defaults:defaults,saveDirectory:root.appendingPathComponent("library"))
        precondition(!libraryReload.isSaveBlocked && library.isDiscovered(in:libraryReload.progress.firstReef))

        // Invalid discoveries are rejected, and a failed write leaves access locked.
        var invalid=FirstReefProgress();invalid.discoveredSchools=[1]
        precondition(!FirstReef.valid(invalid))
        invalid=arrived.firstReef;invalid.discoveredSchools=[3];precondition(!FirstReef.valid(invalid))
        invalid=arrived.firstReef;invalid.discoveredSchools=[2];precondition(!FirstReef.valid(invalid))
        let failed=try fixture(arrived,"failed")
        let failDir=root.appendingPathComponent("failed"),blocker=failDir.appendingPathComponent("progress-backup.json")
        if FileManager.default.fileExists(atPath:blocker.path) {
            try FileManager.default.moveItem(at:blocker,to:failDir.appendingPathComponent("retained-backup.json"))
        }
        try FileManager.default.createDirectory(at:blocker,withIntermediateDirectories:false)
        let beforeFailure=failed.progress
        precondition(!failed.discoverSchool(1) && failed.lastSaveFailed && equal(failed.progress,beforeFailure))
        precondition(!school.isDiscovered(in:failed.progress.firstReef))
        try FileManager.default.moveItem(at:blocker,to:failDir.appendingPathComponent("retained-write-blocker"))
        precondition(failed.discoverSchool(1))
        print("46-Lume school route, separate World 2 library, discovery-only access, free/idempotent entry, relaunch, v34 migration and failed-save rollback verified")
        print("All 512 3x3 states, 256 larger scrambles, all 14 bottom patterns and every guided lesson solve using the taught row method")
        print("Plain-board boundaries, two-world school locations and clear entrance/exit layouts verified")
    }
}
