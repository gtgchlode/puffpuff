import Foundation

/// A compact mini-golf fairway, independent of the quest's branching map.
/// Clearance IDs are the only link: paying in the quest removes the same obstacle here.
enum BonusCourse {
    static let revision = 4
    static let width = 340.0, height = 570.0
    static let tee = ReefPoint(x:80,y:520)
    static let home = ReefPoint(x:260,y:80)
    static let fairway = [tee,.init(x:270,y:420),.init(x:70,y:310),.init(x:270,y:200),home]
    static let laneRadius = 52.0, ballRadius = 7.0, holeRadius = 15.0
    static let currents:[ReefPoint] = [.init(x:220,y:393),.init(x:150,y:266),.init(x:265,y:150)]
    static let currentRadius = 32.0, currentMomentumRetention = 0.72, currentImpulse = 135.0
    static let legacyTee = ReefPoint(x:80,y:490), legacyHome = ReefPoint(x:260,y:100)
    private static let previousCurrents = [6,4,6]
    static let defaultCurrents = [6,1,0]
    static func initialCurrents(_ state:FirstReefProgress)->[Int] {
        guard let bonus=state.bonus,let currents=bonus.currents else {return defaultCurrents}
        // Carry a prior player's custom directions forward, but adapt the old defaults to the new bends.
        if (bonus.courseRevision ?? 2) < revision && currents == previousCurrents {return defaultCurrents}
        return currents
    }
    static func activeCurrents(_ state:FirstReefProgress)->[(position:ReefPoint,direction:Int)] {
        let directions=initialCurrents(state)
        return currents.enumerated().map{($0.element,directions[$0.offset])}
            + (state.bonus?.addedCurrents ?? []).map{($0.position,$0.direction)}
    }
    static func canPlaceCurrent(at point:ReefPoint,in state:FirstReefProgress)->Bool {
        guard point.x.isFinite,point.y.isFinite,
              nearestWater(point,cleared:state.cleared).clearance>=18,
              (point-home).length>=48,
              (state.bonus?.bouncyBlocks ?? []).allSatisfy({($0.position-point).length>=52}),
              activeCurrents(state).allSatisfy({($0.position-point).length>=64}),
              bumpers.filter({!state.cleared.contains($0.clearance ?? "")}).allSatisfy({($0.point-point).length>=$0.radius+18}) else{return false}
        return true
    }
    static func canPlaceBlock(at point:ReefPoint,in state:FirstReefProgress)->Bool {
        point.x.isFinite && point.y.isFinite
            && nearestWater(point,cleared:state.cleared).clearance>=PlacedBouncyBlock.radius+2
            && (point-home).length>=50
            && activeCurrents(state).allSatisfy{($0.position-point).length>=52}
            && (state.bonus?.bouncyBlocks ?? []).allSatisfy{($0.position-point).length>=44}
            && bumpers.filter{!state.cleared.contains($0.clearance ?? "")}.allSatisfy{($0.point-point).length>=$0.radius+PlacedBouncyBlock.radius+3}
    }
    static func currentDirection(_ direction:Int)->ReefPoint {
        let angle = -Double.pi/2+Double(direction)*Double.pi/4
        return .init(x:cos(angle),y:sin(angle))
    }
    static let bumpers: [ReefBumper] = [
        .init(id:"sand",point:.init(x:160,y:478),radius:12,kind:.sand,clearance:"sand"),
        .init(id:"kelp",point:.init(x:220,y:446),radius:12,kind:.kelp,clearance:"kelp"),
        .init(id:"enemy",point:.init(x:175,y:368),radius:12,kind:.enemy,clearance:"enemy"),
        .init(id:"ribbon-kelp",point:.init(x:210,y:233),radius:16,kind:.kelp,clearance:"ribbon-kelp"),
        .init(id:"shell-sand",point:.init(x:105,y:291),radius:15,kind:.sand,clearance:"shell-sand"),
        .init(id:"fin-school",point:.init(x:230,y:110),radius:13,kind:.enemy,clearance:"fin-school")
    ]
    static func nearestWater(_ p:ReefPoint,cleared:Set<String>) -> (center:ReefPoint,radius:Double,clearance:Double) {
        var result=(center:tee,radius:laneRadius,clearance:-Double.infinity)
        for (start,end) in zip(fairway,fairway.dropFirst()) {
            let d=end-start
            let t=min(1,max(0,(p-start).dot(d)/max(0.001,d.dot(d))))
            let q=start+d*t
            let clearance=laneRadius-(p-q).length
            if clearance>result.clearance {result=(q,laneRadius,clearance)}
        }
        if cleared.contains("fin-school") {
            let room=72-(p-home).length
            if room>result.clearance { result=(home,72,room) }
        }
        return result
    }
    static func legacyNearestWater(_ p:ReefPoint,cleared:Set<String>) -> (center:ReefPoint,radius:Double,clearance:Double) {
        let d=legacyHome-legacyTee
        let t=min(1,max(0,(p-legacyTee).dot(d)/max(0.001,d.dot(d))))
        let q=legacyTee+d*t
        let radius=64.0
        var result=(center:q,radius:radius,clearance:radius-(p-q).length)
        if cleared.contains("fin-school") {
            let room=72-(p-legacyHome).length
            if room>result.clearance {result=(legacyHome,72,room)}
        }
        return result
    }
    static func safePosition(_ p:ReefPoint,cleared:Set<String>) -> ReefPoint {
        var result=p
        for _ in 0..<8 {
            let shore=nearestWater(result,cleared:cleared),delta=result-shore.center
            if shore.clearance<ballRadius {
                result=shore.center+delta*((shore.radius-ballRadius-0.2)/max(0.001,delta.length))
            }
            for b in bumpers where !cleared.contains(b.clearance ?? "") {
                let delta=result-b.point,limit=ballRadius+b.radius+0.2
                if delta.length<limit {
                    let normal=delta.length>0.001 ? delta*(1/delta.length) : ReefPoint(x:-1,y:0)
                    result=b.point+normal*limit
                }
            }
        }
        return result
    }
}

struct ReefPoint: Codable, Equatable {
    var x: Double
    var y: Double
    static func + (a: Self, b: Self) -> Self { .init(x: a.x + b.x, y: a.y + b.y) }
    static func - (a: Self, b: Self) -> Self { .init(x: a.x - b.x, y: a.y - b.y) }
    static func * (a: Self, b: Double) -> Self { .init(x: a.x * b, y: a.y * b) }
    var length: Double { hypot(x, y) }
    func dot(_ other: Self) -> Double { x * other.x + y * other.y }
}

struct PlacedReefCurrent:Codable,Identifiable,Equatable {
    var id=UUID()
    let position:ReefPoint
    let direction:Int
}

enum ReefGolfAid:String,CaseIterable,Identifiable {
    case current,block
    var id:String {rawValue}
}
struct PlacedBouncyBlock:Codable,Identifiable,Equatable {
    var id=UUID()
    let position:ReefPoint
    static let radius=19.0
}
enum ReefGolfPhysics {
    /// Shared by the final course and every mini challenge, for fish and PuffPuff.
    @discardableResult static func bounce(_ p:inout ReefPoint,velocity v:inout ReefPoint,
                                         radius:Double,off blocks:[PlacedBouncyBlock])->Bool {
        var hit=false
        for block in blocks {
            let delta=p-block.position,limit=radius+PlacedBouncyBlock.radius
            if delta.length<limit {
                let n=delta.length>0.001 ? delta*(1/delta.length):ReefPoint(x:0,y:-1)
                p=block.position+n*(limit+0.05)
                if v.dot(n)<0 {v=(v-n*(2*v.dot(n)))*0.96;hit=true}
            }
        }
        return hit
    }
}

struct ReefBonusProgress: Codable {
    var position: ReefPoint
    var courseRevision: Int? = nil
    var strokes = 0
    var finished = false
    var holed = false
    var bestStrokes: Int?
    var claimed = false
    var attempts = 1
    var currents: [Int]? = nil
    var addedCurrents:[PlacedReefCurrent]? = nil
    var bouncyBlocks:[PlacedBouncyBlock]? = nil

    var canCollect: Bool {
        finished && holed && !claimed && position == BonusCourse.home
            && (1...FirstReef.unlockLimit).contains(strokes)
            && bestStrokes.map { (1...FirstReef.unlockLimit).contains($0) } == true
    }
}

struct FirstReefProgress: Codable {
    var rescueRevision: Int? = 1
    var bubbaRescued: Bool? = false // Legacy serialized home:2 flag; now means home restored, NOT Bailey rescued.
    var homeDecorations: Set<String>? = []
    var homeRoom: ReefHomeRoom? = nil
    var furnishedRoom: ReefHomeRoom { homeRoom ?? ReefHomeRoom.defaults(owned:homeDecorations ?? []) }
    var hasRestoredHome: Bool { bubbaRescued == true }
    var restoredGardens: Set<String> { food } // Preserve the original serialized quest IDs.
    var glowPuzzleRevision: Int? = 1
    var legacyGolfFinds: Set<String>? = []
    var layoutRevision: Int? = 3
    var position = FirstReef.start
    var food: Set<String> = []
    var treasures: Set<String> = []
    var cleared: Set<String> = []
    var shotsTaken = 0 // Retain the old game's history; bonus strokes are separate.
    var completed = false
    var visited: Set<String>? = ["start"]
    var location: String? = "start"
    var bonus: ReefBonusProgress?
    var nextWorldUnlocked: Bool? = false
    var coveSearches: Set<String>? = []
    // Free map discoveries, separate from paid clearances and campaign levels.
    var discoveredSchools: Set<Int>? = nil
    var clearingRewards: [String:ReefDiscovery]? = nil
    var miniChallenges:[String:ReefMiniAttempt]? = nil
    var hasFoundHome: Bool { completed || visited?.contains("home") == true }
    var hasLocatedHome: Bool { hasRestoredHome || coveSearches?.contains("home:2") == true }
    var hasFoundBailey: Bool { coveSearches?.contains(SecondReef.baileyObjectID) == true }
}

enum SecondReef {
    static let baileyHollowID = "w2-bailey-hollow"
    static let destinationIDs:Set<String> = [
        "w2-entry","w2-shell-shelf","w2-kelp-pocket","w2-whisper-pool","w2-silt-basin",
        "w2-sea-glass-cove","w2-sound-shell","w2-shimmer-ledge","w2-singing-coral",
        "w2-bubble-cut","w2-deep-current","w2-ripple-run","w2-coral-arch",
        "w2-shell-tunnel","w2-anemone-arch","w2-bailey-hollow"
    ]
    static let clueObjectIDs:Set<String> = [
        "w2-entry:1","w2-shell-shelf:2","w2-whisper-pool:0",
        "w2-sea-glass-cove:2","w2-sound-shell:3"
    ]
    static let baileyObjectID = "\(baileyHollowID):2"
    static func contains(_ area:String)->Bool {destinationIDs.contains(area)}
}

struct ReefPickup: Identifiable { let id: String; let point: ReefPoint }
struct ReefBumper: Identifiable {
    enum Kind { case stone, kelp, sand, enemy }
    let id: String
    let point: ReefPoint
    let radius: Double
    let kind: Kind
    var clearance: String? = nil
}
struct ReefClearance: Identifiable { let id: String; let label: String; let cost: Int; let symbol: String }
struct ReefFlightFrame {
    let time: Double
    let position: ReefPoint
    let food: Set<String>
    let treasures: Set<String>
}
struct ReefJourney: Identifiable {
    let id = UUID()
    let puttBegins: Double?
    let clearedObstacle: String?
    let frames: [ReefFlightFrame]
    let outcome: FirstReefProgress
    let newTreasures: Set<String>
    var lifeGift: BloomLifeGift? = nil
    var launchCharge: Double = 0
    var coveDiscovery: String? = nil
    var discoveryText: String? = nil
    var newFood: Set<String> { outcome.food.subtracting(frames.first?.food ?? []) }
    var duration: Double { frames.last?.time ?? 0 }
    func frame(at time: Double) -> ReefFlightFrame {
        let index = frames.lastIndex(where: { $0.time <= time }) ?? 0
        let a = frames[index]
        guard index + 1 < frames.count else { return a }
        let b = frames[index + 1]
        let t = min(1, max(0, (time - a.time) / max(0.001,b.time - a.time)))
        return .init(time: time, position: a.position + (b.position-a.position)*t, food: a.food, treasures: a.treasures)
    }
}

/// The paid exploration graph. Golf data below is retained only to read older saves.
enum FirstReef {
    static let width = 720.0, height = 780.0, radius = 11.0
    static let start = ReefPoint(x: 70, y: 710)
    static let home = ReefPoint(x: 260, y: 100)
    static let turnLimit = 6
    static let par = 4
    static let unlockLimit = par
    struct Destination: Identifiable {
        enum Kind { case path, food, treasure, clearance, home }
        let id: String
        let point: ReefPoint
        let kind: Kind
        let label: String
        var glowCost: Int = 0

        var barrierKind: ReefBumper.Kind? {
            switch id {
            case "kelp", "hint-shell", "ribbon-kelp", "frond-cache": .kelp
            case "sand", "coral-cache", "shell-sand", "lantern-cache": .sand
            case "enemy", "shot-pearl", "fin-school", "pearl-cache": .enemy
            case "w2-coral-arch", "w2-anemone-arch": .kelp
            default: nil
            }
        }
        var actionLabel: String {
            if id == "frond-cache" { return "Search the kelp" }
            if id == "lantern-cache" { return "Uncover the sand" }
            if id == "pearl-cache" { return "Chase off guards" }
            if id == "w2-coral-arch" { return "Open the coral arch" }
            if id == "w2-anemone-arch" { return "Part the anemones" }
            return barrierAction
        }
        private var barrierAction: String {
            switch barrierKind {
            case .kelp: "Push through kelp"
            case .sand: "Sweep away sand"
            case .enemy: "Scare off fish"
            default: label
            }
        }
        var puttingBenefit: String? {
            switch id {
            case "ribbon-kelp": "Opens a straighter putting line"
            case "shell-sand": "Removes a bank-shot obstacle"
            case "fin-school": "Makes more room near home"
            default: nil
            }
        }
        var treasureReward: String {
            switch id {
            case "hint-shell": "+1 hint · +2 lives"
            case "shot-pearl": "+1 lighter"
            case "coral-cache": "15 min now · lives refilled · +2 hints"
            case "frond-cache": "+2 lives"
            case "lantern-cache": "+1 lighter"
            case "pearl-cache": "+2 hints"
            default: ""
            }
        }
        var loot: TreasureLoot {
            switch id {
            case "hint-shell": .init(hints:1,lives:2)
            case "shot-pearl": .init(lighters:1)
            case "coral-cache": .init(hints:2,instantBoost:true)
            case "frond-cache": .init(lives:2)
            case "lantern-cache": .init(lighters:1)
            case "pearl-cache": .init(hints:2)
            default: .init()
            }
        }
        enum ChestAccent { case mint, coral, gold }
        var chestAccent: ChestAccent {
            switch id {
            case "hint-shell", "frond-cache": .mint
            case "shot-pearl", "lantern-cache": .coral
            default: .gold
            }
        }

        var clearanceResult: String {
            switch id {
            case "ribbon-kelp": "Ribbon channel open!"
            case "shell-sand": "Sandy passage clear!"
            case "fin-school": "Home approach clear!"
            case "w2-coral-arch": "The coral arch opens!"
            case "w2-anemone-arch": "The anemones part!"
            case "kelp": "Kelp parted!"
            case "sand": "Sand swept away! Shortcut open."
            case "enemy": "Fish scared off!"
            default: "Path open!"
            }
        }
    }
    struct TreasureLoot {
        var hints=0, shots=0, lives=0, lighters=0
        var instantBoost=false
    }
    static let destinations: [Destination] = [
        .init(id:"start",point:start,kind:.path,label:"Start"),
        .init(id:"south",point:.init(x:165,y:660),kind:.path,label:"Fork"),
        .init(id:"food-sand",point:.init(x:276,y:625),kind:.food,label:"Snack"),
        .init(id:"sand",point:.init(x:275,y:530),kind:.clearance,label:"Sweep away sand",glowCost:22),
        .init(id:"lower",point:.init(x:152,y:495),kind:.path,label:"Fork"),
        .init(id:"kelp",point:.init(x:72,y:425),kind:.clearance,label:"Push through kelp",glowCost:22),
        .init(id:"food-garden",point:.init(x:75,y:320),kind:.food,label:"Snack"),
        .init(id:"enemy",point:.init(x:255,y:360),kind:.clearance,label:"Scare off fish",glowCost:24),
        .init(id:"north",point:.init(x:165,y:250),kind:.path,label:"Fork"),
        .init(id:"food-middle",point:.init(x:76,y:165),kind:.food,label:"Snack"),
        .init(id:"home",point:home,kind:.home,label:"Home"),
        .init(id:"hint-shell",point:.init(x:40,y:555),kind:.treasure,label:"Mint chest",glowCost:14),
        .init(id:"shot-pearl",point:.init(x:270,y:230),kind:.treasure,label:"Coral chest",glowCost:16),
        .init(id:"coral-cache",point:.init(x:45,y:68),kind:.treasure,label:"Golden chest",glowCost:18),
        .init(id:"dead-end",point:.init(x:292,y:720),kind:.path,label:"Quiet cove"),
        // Optional dead-end excursions. None holds a required snack or home.
        .init(id:"ribbon-cove",point:.init(x:30,y:260),kind:.path,label:"Ribbon cove"),
        .init(id:"ribbon-kelp",point:.init(x:145,y:237),kind:.clearance,label:"Push through kelp",glowCost:22),
        .init(id:"shell-shelf",point:.init(x:310,y:225),kind:.path,label:"Shell shelf"),
        .init(id:"shell-sand",point:.init(x:226,y:166),kind:.clearance,label:"Sweep away sand",glowCost:20),
        .init(id:"fin-lookout",point:.init(x:315,y:375),kind:.path,label:"Fin lookout"),
        .init(id:"fin-school",point:.init(x:291,y:170),kind:.clearance,label:"Scare off fish",glowCost:22),
        .init(id:"frond-cache",point:.init(x:24,y:340),kind:.treasure,label:"Kelp find",glowCost:12),
        .init(id:"lantern-cache",point:.init(x:315,y:110),kind:.treasure,label:"Buried find",glowCost:14),
        .init(id:"pearl-cache",point:.init(x:302,y:456),kind:.treasure,label:"Guarded find",glowCost:14),
        .init(id:"w2-entry",point:.init(x:390,y:140),kind:.path,label:"The Hidden Reef"),
        .init(id:"w2-shell-shelf",point:.init(x:470,y:55),kind:.path,label:"Shell shelf"),
        .init(id:"w2-kelp-pocket",point:.init(x:470,y:245),kind:.path,label:"Quiet kelp pocket"),
        .init(id:"w2-whisper-pool",point:.init(x:565,y:145),kind:.path,label:"Whisper pool"),
        .init(id:"w2-silt-basin",point:.init(x:565,y:330),kind:.path,label:"Silt basin"),
        .init(id:"w2-sea-glass-cove",point:.init(x:475,y:405),kind:.path,label:"Sea-glass cove"),
        .init(id:"w2-sound-shell",point:.init(x:625,y:280),kind:.path,label:"Sounding shell"),
        .init(id:"w2-shimmer-ledge",point:.init(x:670,y:390),kind:.path,label:"Shimmer ledge"),
        .init(id:"w2-singing-coral",point:.init(x:520,y:500),kind:.path,label:"Singing coral"),
        .init(id:"w2-bubble-cut",point:.init(x:470,y:575),kind:.path,label:"Bubble cut"),
        .init(id:"w2-deep-current",point:.init(x:625,y:535),kind:.path,label:"Deep current"),
        .init(id:"w2-ripple-run",point:.init(x:535,y:650),kind:.path,label:"Ripple run"),
        .init(id:"w2-coral-arch",point:.init(x:685,y:625),kind:.clearance,label:"Open coral arch",glowCost:20),
        .init(id:"w2-shell-tunnel",point:.init(x:620,y:735),kind:.path,label:"Shell tunnel"),
        .init(id:"w2-anemone-arch",point:.init(x:700,y:475),kind:.clearance,label:"Part the anemones",glowCost:20),
        .init(id:"w2-bailey-hollow",point:.init(x:690,y:685),kind:.path,label:"Hidden hollow")
    ]
    static func node(_ id: String) -> Destination { destinations.first { $0.id == id }! }
    static let food = destinations.filter { $0.kind == .food }.map { ReefPickup(id:$0.id,point:$0.point) }
    static let treasures = destinations.filter { $0.kind == .treasure }.map { ReefPickup(id:$0.id,point:$0.point) }
    static let clearances = destinations.filter { $0.kind == .clearance }.map {
        ReefClearance(id:$0.id,label:$0.label,cost:$0.glowCost,symbol:"sparkles")
    }
    static let bumpers: [ReefBumper] = [
        .init(id:"sand",point:node("sand").point,radius:25,kind:.sand,clearance:"sand"),
        .init(id:"kelp",point:node("kelp").point,radius:22,kind:.kelp,clearance:"kelp"),
        .init(id:"enemy",point:node("enemy").point,radius:22,kind:.enemy,clearance:"enemy"),
        .init(id:"stone-a",point:.init(x:133,y:299),radius:12,kind:.stone),
        .init(id:"shell-sand",point:node("shell-sand").point,radius:12,kind:.sand,clearance:"shell-sand"),
        .init(id:"ribbon-kelp",point:node("ribbon-kelp").point,radius:14,kind:.kelp,clearance:"ribbon-kelp"),
        .init(id:"fin-school",point:node("fin-school").point,radius:16,kind:.enemy,clearance:"fin-school")
    ]
    struct Lane: Identifiable {
        let a: String
        let b: String
        let points: [ReefPoint]
        let radius: Double
        var gate: String? = nil
        var id: String { a + "-" + b }
    }
    static func lane(_ a: String,_ b: String,_ bends: [(Double,Double)] = [], gate: String? = nil) -> Lane {
        let p = [node(a).point] + bends.map { ReefPoint(x:$0.0,y:$0.1) } + [node(b).point]
        return Lane(a:a,b:b,points:curve(p),radius:32,gate:gate)
    }
    static let lanes: [Lane] = [
        lane("start","south"), lane("south","food-sand"), lane("food-sand","sand"),
        lane("sand","lower"), lane("south","hint-shell",[(75,650),(40,603)]),
        lane("hint-shell","lower"), lane("food-sand","dead-end"),
        lane("lower","kelp"), lane("kelp","food-garden"), lane("food-garden","north"),
        lane("lower","enemy",[(235,460)]), lane("enemy","north"),
        lane("north","food-middle"), lane("food-middle","coral-cache"),
        lane("north","shot-pearl"), lane("shot-pearl","home"),
        lane("food-middle","home",[(165,128)]),
        // Clearing the sand also opens a useful central channel for the bonus round.
        lane("lower","north",[(180,380)],gate:"sand"),
        lane("food-garden","ribbon-cove"),
        lane("ribbon-cove","ribbon-kelp",[(45,215),(105,220)]),
        lane("shot-pearl","shell-shelf"),
        lane("shell-shelf","shell-sand",[(307,161)]),
        lane("enemy","fin-lookout"),
        lane("fin-lookout","fin-school",[(315,300),(315,230)]),
        lane("food-garden","home",gate:"ribbon-kelp"),
        lane("ribbon-cove","frond-cache"),
        lane("shell-shelf","lantern-cache"),
        lane("fin-lookout","pearl-cache"),
        lane("home","w2-entry",gate:"world2-unlock"),
        lane("w2-entry","w2-shell-shelf",[(435,85)]),
        lane("w2-entry","w2-kelp-pocket",[(435,220)]),
        lane("w2-shell-shelf","w2-whisper-pool",[(525,82)]),
        lane("w2-kelp-pocket","w2-silt-basin",[(520,290)]),
        lane("w2-silt-basin","w2-whisper-pool",[(620,225)]),
        lane("w2-whisper-pool","w2-sea-glass-cove",[(500,290)]),
        lane("w2-sea-glass-cove","w2-sound-shell",[(555,390)]),
        lane("w2-sound-shell","w2-shimmer-ledge"),
        lane("w2-shimmer-ledge","w2-singing-coral",[(590,470)]),
        lane("w2-singing-coral","w2-bubble-cut",[(480,535)]),
        lane("w2-bubble-cut","w2-deep-current",[(575,560)]),
        lane("w2-deep-current","w2-ripple-run",[(590,620)]),
        lane("w2-ripple-run","w2-coral-arch"),
        lane("w2-coral-arch","w2-shell-tunnel",[(665,700)],gate:"w2-coral-arch"),
        lane("w2-shell-tunnel","w2-anemone-arch",[(690,585)]),
        lane("w2-anemone-arch","w2-bailey-hollow",[(705,570)],gate:"w2-anemone-arch")
    ]
    private static func curve(_ p: [ReefPoint]) -> [ReefPoint] {
        var result:[ReefPoint] = []
        for i in 0..<(p.count-1) {
            let a=p[max(0,i-1)], b=p[i], c=p[i+1], d=p[min(p.count-1,i+2)]
            for j in 0..<18 {
                let t=Double(j)/18,t2=t*t,t3=t2*t
                result.append((b*2+(c-a)*t+(a*2-b*5+c*4-d)*t2+(b*3-a-c*3+d)*t3)*0.5)
            }
        }
        return result+[p.last!]
    }
    static func activeLanes(_ state: FirstReefProgress) -> [Lane] {
        lanes.filter { lane in
            guard let gate=lane.gate else{return true}
            return gate == "world2-unlock" ? state.completed:state.cleared.contains(gate)
        }
    }
    static func nearestWater(_ p: ReefPoint, cleared: Set<String> = []) -> (center: ReefPoint, radius: Double, clearance: Double) {
        var best = (center:start,radius:32.0,clearance:-Double.infinity)
        for lane in lanes where !SecondReef.destinationIDs.contains(lane.a) && !SecondReef.destinationIDs.contains(lane.b)
            && (lane.gate.map(cleared.contains) ?? true) {
            for i in 1..<lane.points.count {
                let a=lane.points[i-1],d=lane.points[i]-a
                let t=min(1,max(0,(p-a).dot(d)/max(0.001,d.dot(d))))
                let q=a+d*t,room=lane.radius-(p-q).length
                if room > best.clearance { best=(q,lane.radius,room) }
            }
        }
        if cleared.contains("fin-school") {
            let room = 44 - (p-home).length
            if room > best.clearance { best = (home,44,room) }
        }
        return best
    }
    static func safePosition(_ p: ReefPoint, cleared: Set<String>) -> ReefPoint {
        let shore=nearestWater(p,cleared:cleared),d=p-shore.center
        return shore.clearance >= radius ? p : shore.center+d*((shore.radius-radius-0.2)/max(0.001,d.length))
    }
    static func neighbors(_ id:String,state:FirstReefProgress) -> [String] {
        activeLanes(state).compactMap { $0.a == id ? $0.b : $0.b == id ? $0.a : nil }
    }
    static func isBlocked(_ id:String,state:FirstReefProgress) -> Bool {
        if state.coveSearches != nil {
            if id == "home" && state.completed {return false}
            return !ReefCove.passageOpen(id,in:state)
        }
        let destination = node(id)
        return destination.kind == .clearance && !state.cleared.contains(id)
            || destination.kind == .treasure && !state.treasures.contains(id)
    }
    /// Only a reached, unblocked stop reveals the next choices. Unknown choices hide their contents.
    static func visibleIDs(_ state:FirstReefProgress) -> Set<String> {
        let visited=state.visited ?? ["start"]
        var result=visited
        for id in visited where !isBlocked(id,state:state) || id == "home" && state.completed {
            result.formUnion(neighbors(id,state:state))
        }
        return result
    }
    static func route(to end:String,state:FirstReefProgress,unrestricted:Bool=false) -> [String]? {
        let start=state.location ?? "start",visited=state.visited ?? ["start"]
        var previous=[start:start],queue=[start],cursor=0
        while cursor < queue.count && previous[end] == nil {
            let current=queue[cursor];cursor += 1
            // At a blocked stop you can always retreat along already explored paths.
            for next in neighbors(current,state:state) where previous[next] == nil {
                if !unrestricted {
                    if current != start && (!visited.contains(current) || isBlocked(current,state:state)) { continue }
                    if isBlocked(current,state:state) && !visited.contains(next) { continue }
                }
                previous[next]=current;queue.append(next)
            }
        }
        guard previous[end] != nil else { return nil }
        var path=[end]
        while path.last != start { path.append(previous[path.last!]!) }
        return path.reversed()
    }
    static func cost(to destination:Destination,from state:FirstReefProgress) -> Int {
        if state.coveSearches != nil {return 0}
        // First arrival reveals the blockage for free. Only the next tap clears it.
        return (state.visited?.contains(destination.id) ?? false) && isBlocked(destination.id, state: state)
            ? destination.glowCost : 0
    }
    static func visit(_ destination:Destination,from state:FirstReefProgress) -> ReefJourney? {
        guard visibleIDs(state).contains(destination.id),
              let route=route(to:destination.id,state:state) else { return nil }
        var next=state,points=[state.position]
        for (a,b) in zip(route,route.dropFirst()) {
            guard let lane=activeLanes(state).first(where:{ ($0.a == a && $0.b == b) || ($0.a == b && $0.b == a) }) else { return nil }
            points += lane.a == a ? lane.points : Array(lane.points.reversed())
        }
        points.append(destination.point)
        let wasVisited=state.visited?.contains(destination.id) ?? false
        next.visited = (state.visited ?? ["start"]).union([destination.id])
        next.location=destination.id;next.position=destination.point
        var cleared:String?
        if state.coveSearches == nil && destination.kind == .clearance && wasVisited && !state.cleared.contains(destination.id) {
            next.cleared.insert(destination.id);cleared=destination.id
        }
        if state.coveSearches == nil && destination.kind == .food { next.food.insert(destination.id) }
        if state.coveSearches == nil && destination.kind == .treasure && wasVisited && !state.treasures.contains(destination.id) {
            next.treasures.insert(destination.id); cleared=destination.id
        }
        if next.rescueRevision == nil && destination.kind == .home && next.food.count == 3 { next.completed=true; next.nextWorldUnlocked=true }
        // Quest discoveries and clearances carry into bonus golf without moving its tee.
        var frames=[ReefFlightFrame(time:0,position:state.position,food:state.food,treasures:state.treasures)]
        var elapsed=0.0,last=state.position
        for point in points.dropFirst() where (point-last).length > 0.01 {
            elapsed += (point-last).length/175
            frames.append(.init(time:elapsed,position:point,food:state.food,treasures:state.treasures));last=point
        }
        elapsed += 0.2
        frames.append(.init(time:elapsed,position:next.position,food:next.food,treasures:next.treasures))
        return .init(puttBegins:nil,clearedObstacle:cleared,frames:frames,outcome:next,newTreasures:next.treasures.subtracting(state.treasures))
    }
    static func migrated(_ state:FirstReefProgress) -> FirstReefProgress {
        guard (state.layoutRevision ?? 1) < 3 else { return state }
        var next=state
        let y=(state.layoutRevision ?? 1) == 1 ? state.position.y/480*height : state.position.y
        let p=ReefPoint(x:state.position.x,y:y)
        let nearest=destinations.filter{!SecondReef.contains($0.id)}
            .min { ($0.point-p).length < ($1.point-p).length }!.id
        next.location=state.completed ? "home" : state.food.isEmpty && state.shotsTaken == 0 ? "start" : nearest
        next.position=node(next.location!).point
        next.visited=["start"]
        // Old saves had no fog; retain access to their earned stops and current position.
        let earned=state.food.union(state.treasures).union(state.cleared).union([next.location!])
        var walker=next;walker.location="start"
        for id in earned { next.visited!.formUnion(route(to:id,state:walker,unrestricted:true) ?? [id]) }
        next.layoutRevision=3;next.nextWorldUnlocked=false
        return next
    }
    static func bonusTee(_ state:FirstReefProgress) -> ReefPoint {
        BonusCourse.tee
    }
    static func newBonus(_ state:FirstReefProgress) -> ReefBonusProgress {
        var result=ReefBonusProgress(position:bonusTee(state))
        result.courseRevision=BonusCourse.revision
        result.currents=BonusCourse.initialCurrents(state)
        result.bestStrokes=state.bonus?.bestStrokes
        result.attempts=(state.bonus?.attempts ?? 0)+1
        return result
    }
    struct BonusReward { let title:String;let glow:Int;let shots:Int;let hints:Int }
    static func reward(for strokes:Int) -> BonusReward {
        switch strokes {
        case 1: .init(title:"Hole in one!",glow:12,shots:3,hints:3)
        case 2: .init(title:"Eagle",glow:10,shots:3,hints:2)
        case 3: .init(title:"Birdie",glow:8,shots:2,hints:1)
        case 4: .init(title:"Par",glow:5,shots:1,hints:1)
        case 5...turnLimit: .init(title:"Over par",glow:0,shots:0,hints:0)
        default: .init(title:"No bonus",glow:0,shots:0,hints:0)
        }
    }
    /// Fixed-step pool-like motion. No reward or save side effects live in the renderer.
    static func putt(drag:ReefPoint,from state:FirstReefProgress) -> ReefJourney? {
        guard var bonus=state.bonus, !bonus.finished,!bonus.claimed,
              (0..<turnLimit).contains(bonus.strokes),
              drag.x.isFinite,drag.y.isFinite,drag.length >= 6 else { return nil }
        var next=state,p=bonus.position
        let home=BonusCourse.home
        let radius=BonusCourse.ballRadius
        let strength=min(1,drag.length/110)
        var v=drag*(1/drag.length)*(90+strength*350)
        var frames=[ReefFlightFrame(time:0,position:p,food:state.food,treasures:state.treasures)]
        let dt=1.0/120.0
        var time=0.0,holed=false
        var touched=Set<Int>()
        let currents=BonusCourse.activeCurrents(state)
        for step in 1...1200 {
            let previous=p
            p=p+v*dt;time += dt
            let shore=BonusCourse.nearestWater(p,cleared:state.cleared)
            if shore.clearance < radius {
                let delta=p-shore.center,n=delta*(1/max(0.0001,delta.length))
                p=shore.center+n*(shore.radius-radius-0.1)
                if v.dot(n)>0 { v=(v-n*(2*v.dot(n)))*0.86 }
            }
            for b in BonusCourse.bumpers where b.clearance.map({!state.cleared.contains($0)}) ?? true {
                let delta=p-b.point,limit=radius+b.radius
                if delta.length < limit {
                    let n=delta.length > 0.001 ? delta*(1/delta.length) : ReefPoint(x:1,y:0)
                    p=b.point+n*(limit+0.1)
                    if v.dot(n)<0 { v=(v-n*(2*v.dot(n)))*0.78 }
                }
            }
            ReefGolfPhysics.bounce(&p,velocity:&v,radius:radius,off:bonus.bouncyBlocks ?? [])
            for i in currents.indices where !touched.contains(i) && (p-currents[i].position).length<BonusCourse.currentRadius {
                // A push steers once through the bend; it never homes toward the doorway.
                v=v*BonusCourse.currentMomentumRetention+BonusCourse.currentDirection(currents[i].direction)*BonusCourse.currentImpulse
                touched.insert(i)
            }
            // Swept capture prevents a fast putt from stepping over the entrance.
            let segment=p-previous
            let t=min(1,max(0,(home-previous).dot(segment)/max(0.001,segment.dot(segment))))
            if (home-(previous+segment*t)).length < BonusCourse.holeRadius {
                p=home;holed=true
            }
            let speed=v.length
            v=v*(max(0,speed-95*dt)/max(0.001,speed))
            if step.isMultiple(of:4) || holed || v.length < 3 {
                frames.append(.init(time:time,position:p,food:state.food,treasures:state.treasures))
            }
            if holed || v.length < 3 { break }
        }
        p=BonusCourse.safePosition(p,cleared:state.cleared)
        if holed { p=home }
        bonus.position=p;bonus.strokes += 1;bonus.holed=holed
        bonus.finished=holed || bonus.strokes >= turnLimit
        if holed { bonus.bestStrokes=min(bonus.bestStrokes ?? turnLimit+1,bonus.strokes) }
        next.bonus=bonus
        frames.append(.init(time:time+0.01,position:p,food:state.food,treasures:state.treasures))
        return .init(puttBegins:0,clearedObstacle:nil,frames:frames,outcome:next,newTreasures:[],launchCharge:strength)
    }
    static func valid(_ p:FirstReefProgress) -> Bool {
        let revision=p.layoutRevision ?? 1
        guard (1...3).contains(revision),p.position.x.isFinite,p.position.y.isFinite,
              (0...width).contains(p.position.x),(0...(revision == 1 ? 480:height)).contains(p.position.y),
              p.food.isSubset(of:Set(food.map(\.id))),p.treasures.isSubset(of:Set(treasures.map(\.id))),
              p.cleared.isSubset(of:Set(clearances.map(\.id))),p.shotsTaken>=0,
              !p.completed || p.food.count == 3 else { return false }
        if let searches=p.coveSearches,!searches.isSubset(of:ReefCove.allIDs) {return false}
        if let rewards=p.clearingRewards {
            guard Set(rewards.keys).isSubset(of:p.coveSearches ?? []),
                  rewards.allSatisfy({id,item in
                      ReefCove.allIDs.contains(id) && [.shot,.hint,.life,.lighter,.currentAdder,.bouncyBlock].contains(item)
                  }) else{return false}
        }
        if let attempts=p.miniChallenges {
            for (id,attempt) in attempts {
                guard let object=destinations.flatMap({ReefCove.objects(in:$0.id)}).first(where:{$0.id==id}),
                      object.legacyChallengeKind==attempt.kind,ReefMiniChallenge.valid(attempt),
                      attempt.result != .won || p.coveSearches?.contains(id)==true else{return false}
            }
        }
        if let schools = p.discoveredSchools {
            guard schools.isSubset(of: Set(ReefCove.schools.map(\.world))),
                  schools.allSatisfy({ world in
                      ReefCove.school(forWorld: world).map { p.visited?.contains($0.area) == true } ?? false
                  }) else { return false }
        }
        if revision < 3 { return true }
        guard let visited=p.visited,let location=p.location,let unlocked=p.nextWorldUnlocked,
              visited.isSubset(of:Set(destinations.map(\.id))),visited.contains(location),visited.contains("start"),
              p.position == node(location).point else { return false }
        if let b=p.bonus {
            if let currents=b.currents, currents.count != 3 || !currents.allSatisfy({(0..<8).contains($0)}) {return false}
            if let additions=b.addedCurrents {
                guard Set(additions.map(\.id)).count==additions.count else{return false}
                var tested=p;tested.bonus?.addedCurrents=[]
                for current in additions {
                    guard (0..<8).contains(current.direction),BonusCourse.canPlaceCurrent(at:current.position,in:tested) else{return false}
                    tested.bonus?.addedCurrents?.append(current)
                }
            }
            if let blocks=b.bouncyBlocks {
                guard Set(blocks.map(\.id)).count==blocks.count else{return false}
                var tested=p;tested.bonus?.bouncyBlocks=[]
                for block in blocks {
                    guard BonusCourse.canPlaceBlock(at:block.position,in:tested) else{return false}
                    tested.bonus?.bouncyBlocks?.append(block)
                }
            }
            let currentCourse=b.courseRevision == BonusCourse.revision
            let previousCourse=b.courseRevision == 2 || b.courseRevision == 3
            let holePosition=currentCourse ? BonusCourse.home : previousCourse ? BonusCourse.legacyHome : BonusCourse.home
            let room=currentCourse ? BonusCourse.nearestWater(b.position,cleared:p.cleared).clearance :
                previousCourse ? BonusCourse.legacyNearestWater(b.position,cleared:p.cleared).clearance :
                nearestWater(b.position,cleared:p.cleared).clearance
            guard p.completed,b.position.x.isFinite,b.position.y.isFinite,
                  b.courseRevision == nil || currentCourse || previousCourse,
                  room >= (currentCourse || previousCourse ? BonusCourse.ballRadius : radius)-0.5,
                  (0...turnLimit).contains(b.strokes),b.attempts > 0,
                  b.bestStrokes.map({(1...turnLimit).contains($0)}) ?? true,
                  b.finished == (b.holed || b.strokes == turnLimit),
                  !b.holed || (b.position == holePosition && b.strokes > 0 && b.bestStrokes != nil),
                  !b.claimed || b.bestStrokes != nil,
                  p.glowPuzzleRevision != nil || unlocked == b.claimed else { return false }
        } else if p.glowPuzzleRevision == nil && unlocked { return false }
        if p.glowPuzzleRevision != nil {
            guard p.glowPuzzleRevision == 1, unlocked == p.completed,
                  !p.completed || visited.contains("home"),
                  (p.legacyGolfFinds ?? []).isSubset(of:p.coveSearches ?? []) else {return false}
        }
        if let revision=p.rescueRevision {
            guard revision == 1, p.bubbaRescued != nil,
                  (p.homeDecorations ?? []).isSubset(of:Set(ReefHomeItem.shopItems.map(\.rawValue))),
                  p.completed == (p.food.count == 3 && p.hasRestoredHome),
                  !p.hasRestoredHome || (visited.contains("home") && p.coveSearches?.contains("home:2") == true) else {return false}
        }
        let enteredSecondReef = !visited.isDisjoint(with:SecondReef.destinationIDs)
        guard !enteredSecondReef || (p.completed && p.hasRestoredHome && p.hasLocatedHome),
              !p.hasFoundBailey || (enteredSecondReef && visited.contains(SecondReef.baileyHollowID)) else{return false}
        guard p.furnishedRoom.valid(owned:p.homeDecorations ?? []) else {return false}
        return true
    }
}


/// World pacing is design data, never a counter or a required puzzle-number range.
enum ReefWorldPlan {
    struct World: Identifiable {
        let id:Int
        let title:String
        let story:String
        let glowWins:ClosedRange<Int>
        let built:Bool
    }
    static let worlds:[World] = [
        .init(id:1,title:"The Faded Garden",story:"A storm buried PuffPuff’s shell-roof home beneath sand and trampled kelp. Search the reef, follow shell clues and relight three coral gardens along the way.",glowWins:50...100,built:true),
        .init(id:2,title:"The Hidden Reef",story:"Search the hidden reef for Bailey, a little clownfish lost in the dark. Clues along the way hint where PuffPuff should look.",glowWins:75...125,built:true),
        .init(id:3,title:"The Deep Blue",story:"Awaken the deep coral lights and guide a baby sea turtle back to its mom.",glowWins:100...150,built:false),
        .init(id:4,title:"The Kelp Maze",story:"Light a safe route through the kelp and rescue Seabiscuit the seahorse.",glowWins:100...150,built:false)
    ]
}

enum ReefHomeItem:String,CaseIterable,Identifiable {
    case shellSeat,pearlLantern,coralPlanter,rug,heartChandelier
    var id:String {rawValue}
    var title:String {switch self {case .shellSeat:"Shell bed";case .pearlLantern:"Pearl lantern";case .coralPlanter:"Coral planter";case .rug:"Rug";case .heartChandelier:"Heart chandelier"}}
    var cost:Int {switch self {case .shellSeat:12;case .pearlLantern:18;case .coralPlanter:15;case .rug,.heartChandelier:0}}
    var isBuiltIn:Bool {self == .rug || self == .heartChandelier}
    static var shopItems:[Self] {allCases.filter{!$0.isBuiltIn}}
    static var builtInItems:[Self] {allCases.filter(\.isBuiltIn)}
    // Floor coverings and ceiling fixtures can share floor space with furniture.
    static var drawOrder:[Self] {[.rug,.heartChandelier,.shellSeat,.pearlLantern,.coralPlanter]}
    var homePosition:ReefPoint {
        switch self {
        case .shellSeat:.init(x:0.23,y:0.69)
        case .pearlLantern:.init(x:0.53,y:0.59)
        case .coralPlanter:.init(x:0.78,y:0.73)
        case .rug:.init(x:0.5,y:229.0/300)
        case .heartChandelier:.init(x:148.0/300,y:102.0/300)
        }
    }
    var useTitle:String {switch self {case .shellSeat:"Lie down";case .pearlLantern:"Light";case .coralPlanter:"Play";case .rug:"Swim onto rug";case .heartChandelier:"Play with heart"}}
}

/// Normalized room coordinates keep arrangements independent of screen size and zoom.
struct ReefHomePlacement:Codable,Equatable {
    var position:ReefPoint
    var flipped=false
}
struct ReefHomeRoom:Codable,Equatable {
    var placements:[String:ReefHomePlacement]=[:]
    var lanternOn=true
    // Legacy visibility settings remain readable; missing means originally visible.
    var hiddenDecorations:Set<String>? = nil
    // nil uses the original built-in positions; an empty dictionary means stored.
    var decorationPlacements:[String:ReefHomePlacement]? = nil
    func placement(for item:ReefHomeItem)->ReefHomePlacement? {
        let stored:ReefHomePlacement?
        if !item.isBuiltIn {stored=placements[item.id]}
        else if let decorationPlacements {stored=decorationPlacements[item.id]}
        else {stored=(hiddenDecorations ?? []).contains(item.id) ? nil:.init(position:item.homePosition)}
        guard var displayed=stored else{return nil}
        // Older saves may have furniture on the wall or beyond the floor edge.
        // Display it safely without rewriting ownership, progress, or stored room data.
        displayed.position=Self.clamped(displayed.position,for:item)
        return displayed
    }
    mutating func setPlacement(_ item:ReefHomeItem,_ placement:ReefHomePlacement?) {
        if item.isBuiltIn {
            if decorationPlacements == nil {
                decorationPlacements=Dictionary(uniqueKeysWithValues:ReefHomeItem.builtInItems.compactMap { item in
                    self.placement(for:item).map{(item.id,$0)}
                })
            }
            decorationPlacements?[item.id]=placement
        } else {placements[item.id]=placement}
    }
    static func defaults(owned:Set<String>)->Self {
        var room=Self()
        for item in ReefHomeItem.shopItems where owned.contains(item.id) {
            room.placements[item.id] = .init(position:item.homePosition)
        }
        return room
    }
    static func validPosition(_ p:ReefPoint,for item:ReefHomeItem = .shellSeat)->Bool {
        guard p.x.isFinite,p.y.isFinite else{return false}
        let safe=clamped(p,for:item)
        return abs(p.x-safe.x)<0.00000001 && abs(p.y-safe.y)<0.00000001
    }
    static func clamped(_ p:ReefPoint,for item:ReefHomeItem = .shellSeat)->ReefPoint {
        guard p.x.isFinite,p.y.isFinite else{return item.homePosition}
        if item == .heartChandelier {
            return .init(x:min(0.84,max(0.16,p.x)),y:min(0.48,max(0.30,p.y)))
        }
        let bounds=ReefHomeGeometry.horizontalRange(for:item)
        let x=min(bounds.upperBound,max(bounds.lowerBound,p.x))
        let floor=ReefHomeGeometry.floorCenterRange(at:x,for:item)
        return .init(x:x,y:min(floor.upperBound,max(floor.lowerBound,p.y)))
    }
    private static func validSavedPosition(_ p:ReefPoint,for item:ReefHomeItem)->Bool {
        // Accept the historic ranges when decoding. Stricter floor constraints apply
        // to all new moves and to presentation, without invalidating existing saves.
        guard p.x.isFinite,p.y.isFinite else{return false}
        switch item {
        case .rug:return (0.25...0.75).contains(p.x) && (0.66...0.84).contains(p.y)
        case .heartChandelier:return (0.16...0.84).contains(p.x) && (0.30...0.48).contains(p.y)
        default:return (0.12...0.88).contains(p.x) && (0.46...0.86).contains(p.y)
        }
    }
    func canPlace(_ item:ReefHomeItem,at p:ReefPoint)->Bool {
        Self.validPosition(p,for:item) && (item.isBuiltIn || placements.allSatisfy { key,_ in
            guard key != item.id,let other=ReefHomeItem(rawValue:key),let displayed=placement(for:other) else{return true}
            return Self.separated(p,displayed.position)
        })
    }
    private static func separated(_ a:ReefPoint,_ b:ReefPoint)->Bool {
        abs(a.x-b.x)>0.15 || abs(a.y-b.y)>0.13
    }
    func firstSpace(for item:ReefHomeItem)->ReefPoint? {
        if canPlace(item,at:item.homePosition) {return item.homePosition}
        for y in [0.59,0.73,0.83] {for x in [0.18,0.38,0.60,0.82] {
            let p=Self.clamped(.init(x:x,y:y),for:item);if canPlace(item,at:p) {return p}
        }}
        return nil
    }
    func valid(owned:Set<String>)->Bool {
        guard (hiddenDecorations ?? []).isSubset(of:Set(ReefHomeItem.builtInItems.map(\.id))),
              (decorationPlacements ?? [:]).allSatisfy({key,value in
                  guard let item=ReefHomeItem(rawValue:key),item.isBuiltIn else{return false}
                  return Self.validSavedPosition(value.position,for:item)
              }),placements.allSatisfy({key,value in
                  guard let item=ReefHomeItem(rawValue:key),!item.isBuiltIn,owned.contains(key) else{return false}
                  return Self.validSavedPosition(value.position,for:item)
              }) else{return false}
        let items=Array(placements.keys)
        func separated(displayed:Bool)->Bool {
            for (i,a) in items.enumerated() {for b in items.dropFirst(i+1) {
                let pa=displayed ? placement(for:ReefHomeItem(rawValue:a)!)!.position:placements[a]!.position
                let pb=displayed ? placement(for:ReefHomeItem(rawValue:b)!)!.position:placements[b]!.position
                if !Self.separated(pa,pb) {return false}
            }}
            return true
        }
        // Historic arrangements remain readable; new moves compare visible positions.
        return separated(displayed:false) || separated(displayed:true)
    }
}

/// Geometry matches the 300-unit Affinity room, normalized for every screen and zoom.
enum ReefHomeGeometry {
    struct Footprint {
        let offset:ReefPoint
        let radius:ReefPoint
    }
    static func footprint(for item:ReefHomeItem)->Footprint {
        // Include outline thickness and a small clearance around each floor contact.
        switch item {
        case .rug:return .init(offset:.init(x:0,y:0),radius:.init(x:60.0/300,y:24.0/300))
        case .shellSeat:return .init(offset:.init(x:-0.001,y:0.076),radius:.init(x:0.073,y:0.024))
        case .pearlLantern:return .init(offset:.init(x:-0.0035,y:0.09),radius:.init(x:0.038,y:0.020))
        case .coralPlanter:return .init(offset:.init(x:0,y:0),radius:.init(x:0.046,y:0.018))
        case .heartChandelier:return .init(offset:.init(x:0,y:0),radius:.init(x:0,y:0))
        }
    }
    static func horizontalRange(for item:ReefHomeItem)->ClosedRange<Double> {
        switch item {
        case .rug:0.30...0.70
        case .shellSeat:0.18...0.82
        default:0.15...0.85
        }
    }
    static func floorCenterRange(at x:Double,for item:ReefHomeItem)->ClosedRange<Double> {
        let foot=footprint(for:item)
        var lower=item == .rug ? 0.66:0.46,upper=item == .rug ? 0.84:0.86
        // Test the entire contact ellipse, not the object's visual center.
        // Half a source unit of clearance covers interpolation between samples.
        for i in 0..<48 {
            let angle=Double(i)*2*Double.pi/48
            let dx=foot.offset.x+cos(angle)*foot.radius.x
            let dy=foot.offset.y+sin(angle)*foot.radius.y
            let floor=floorRange(at:x+dx)
            lower=max(lower,floor.lowerBound-dy+0.5/300)
            upper=min(upper,floor.upperBound-dy-0.5/300)
        }
        return lower...max(lower,upper)
    }
    static func floorRange(at normalizedX:Double)->ClosedRange<Double> {
        let x=min(276,max(22,normalizedX*300))
        let top:Double
        if x<29 {top=253+(x-22)*(172-253)/7}
        else if x>269 {top=172+(x-269)*(255-172)/7}
        else {top=curveY(at:x,xs:(29,82,216,269),ys:(172,185,186,172))}
        let bottom=curveY(at:x,xs:(22,70,225,276),ys:(253,284,283,255))
        return (top/300)...(bottom/300)
    }
    static func ceilingY(at normalizedX:Double)->Double {
        let x=min(252,max(48,normalizedX*300))
        return (x<=119 ? curveY(at:x,xs:(23,18,68,119),ys:(91,44,29,39)):
                    curveY(at:x,xs:(119,171,251,270),ys:(39,20,36,73)))/300
    }
    private static func curveY(at x:Double,xs:(Double,Double,Double,Double),ys:(Double,Double,Double,Double))->Double {
        func cubic(_ values:(Double,Double,Double,Double),_ t:Double)->Double {
            let u=1-t
            return u*u*u*values.0+3*u*u*t*values.1+3*u*t*t*values.2+t*t*t*values.3
        }
        var low=0.0,high=1.0
        for _ in 0..<32 {
            let t=(low+high)/2
            if cubic(xs,t)<x {low=t}else {high=t}
        }
        return cubic(ys,(low+high)/2)
    }
}
