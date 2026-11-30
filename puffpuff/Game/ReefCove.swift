import Foundation

/// Stable authored discoveries inside the existing saved quest areas.
enum ReefCove {
    struct School: Equatable {
        let world: Int
        let area: String
        let title: String
        func isDiscovered(in progress: FirstReefProgress) -> Bool {
            progress.discoveredSchools?.contains(world) == true && progress.visited?.contains(area) == true
        }
    }
    // The shortest route to Coral crossing costs 46 Lumes: roughly 12–16 Glow wins.
    static let schools = [School(world: 1, area: "lower", title: "Glow school"),
                          School(world: 2, area: "w2-shell-shelf", title: "Shell library")]
    static func school(in area: String) -> School? { schools.first { $0.area == area } }
    static func school(forWorld world: Int) -> School? { schools.first { $0.world == world } }
    static func schoolPoint(width: Double, height: Double) -> ReefPoint { .init(x: width / 2, y: height - 50) }

    enum Find { case passage,food,home,treasure,coral,hint,lives,lighter,clue,bailey }
    struct Object:Identifiable {
        let area:String
        let slot:Int
        let find:Find
        let barrier:ReefBumper.Kind
        let baseCost:Int
        var legacyChallengeKind:ReefMiniKind? {
            guard !SecondReef.contains(area),!isGift,find != .food,find != .clue,find != .bailey else{return nil}
            return barrier == .kelp ? .kelp:barrier == .enemy ? .enemy:nil
        }
        var cost:Int {baseCost}
        var id:String {"\(area):\(slot)"}
        var isHomeClue:Bool {area == "kelp" && slot == 1 && find == .passage}
        var isBaileyClue:Bool {SecondReef.clueObjectIDs.contains(id)}
        var clueDestinationArea:String? {
            switch id {
            case "w2-entry:1": "w2-shell-shelf"
            case "w2-shell-shelf:2": "w2-whisper-pool"
            case "w2-whisper-pool:0": "w2-sea-glass-cove"
            case "w2-sea-glass-cove:2": "w2-sound-shell"
            case "w2-sound-shell:3": "w2-shimmer-ledge"
            default:nil
            }
        }
        var isStoryClue:Bool {isHomeClue || isBaileyClue}
        var isHomeObject:Bool {area == "home" && find == .home}
        var isBaileyObject:Bool {id == SecondReef.baileyObjectID && find == .bailey}
        var isGift:Bool {[Find.hint,.lives,.lighter].contains(find)}
        // A closed chest may hide a quest item as well as optional supplies.
        var isChest:Bool {isGift}
        var action:String {
            if isChest { return "Open" }
            if isHomeObject { return "Sweep away the sand" }
            if isHomeClue { return "Clear kelp" }
            if isBaileyClue { return "Shell clue" }
            if isBaileyObject { return "Look behind the coral" }
            if find == .food { return "Relight garden" }
            if find == .home { return "Relight home" }
            return switch barrier {
            case .kelp:"Clear kelp"
            case .sand:"Sweep sand"
            case .enemy:"Scare off fish"
            case .stone:"Lift shells"
            }
        }
        // Authored surprises, recorded only on a newly paid clearance.
        var clearingReward:ReefDiscovery? {
            guard !isChest,!isStoryClue,find == .coral || find == .passage,
                  barrier == .kelp || barrier == .sand,
                  let index=FirstReef.destinations.firstIndex(where:{$0.id == area}) else{return nil}
            let rewards:[ReefDiscovery]=[.hint,.hint,.life,.lighter,.life]
            return rewards[(index+slot)%rewards.count]
        }
        var result:String {
            if isHomeClue { return "A crushed shell-roof fragment points toward home." }
            if isHomeObject { return "PuffPuff’s coral cottage! You found your home." }
            if isBaileyClue { return "A clue to Bailey." }
            if isBaileyObject { return "Bailey! You found him." }
            return switch find {
            case .passage: "Passage found"
            case .food:"Garden glowing!"
            case .home:"Home is glowing!"
            case .treasure:FirstReef.node(area).treasureReward
            case .coral:"Coral lit"
            case .hint:"+1 hint"
            case .lives:"+2 lives"
            case .lighter:"+1 lighter"
            case .clue:"A clue to Bailey."
            case .bailey:"Bailey! You found him."
            }
        }
        func thoughtBubble(in state:FirstReefProgress)->String? {
            if isHomeClue {return state.hasLocatedHome ? nil:"Maybe it points toward my house."}
            guard isBaileyClue,!state.hasFoundBailey else{return nil}
            return switch id {
            case "w2-entry:1": "These bubbles drift toward the shell shelf. Maybe Bailey went that way."
            case "w2-shell-shelf:2": "A tiny orange-and-white scale. Bailey may have passed toward the quiet pool."
            case "w2-whisper-pool:0": "A soft trail of bubbles leads deeper into the reef. I should keep looking."
            case "w2-sea-glass-cove:2": "Someone squeezed through this narrow gap. Maybe Bailey is close."
            case "w2-sound-shell:3": "I hear tiny splashes beyond the shimmer ledge. Could that be Bailey?"
            default:nil
            }
        }
    }
    static let supplyAreas:Set<String> = ["start","south","lower","north","home","ribbon-cove","shell-shelf","fin-lookout"]
    // Original base prices retain the 50–100 Bloom-win economy.
    private static let passageCosts:[String:Int] = [
        "start":10,"south":16,"food-sand":20,"lower":22,"food-garden":22,
        "north":22,"food-middle":22,"home":16,"hint-shell":20,"shot-pearl":22,
        "coral-cache":16,"dead-end":12,"ribbon-cove":18,"shell-shelf":18,
        "fin-lookout":18,"frond-cache":14,"lantern-cache":14,"pearl-cache":14,
        "w2-entry":16,"w2-shell-shelf":18,"w2-kelp-pocket":18,"w2-whisper-pool":18,
        "w2-silt-basin":18,"w2-sea-glass-cove":20,"w2-sound-shell":18,
        "w2-shimmer-ledge":20,"w2-singing-coral":20,"w2-bubble-cut":18,
        "w2-deep-current":20,"w2-ripple-run":20,"w2-shell-tunnel":20,
        "w2-anemone-arch":20,"w2-bailey-hollow":16
    ]
    private static let snackCosts:[String:Int] = ["food-sand":20,"food-garden":22,"food-middle":24]
    private static let deepCoves:Set<String> = [
        "home","shot-pearl","coral-cache","ribbon-cove","ribbon-kelp",
        "shell-shelf","shell-sand","fin-lookout","fin-school",
        "frond-cache","lantern-cache","pearl-cache"
    ]
    private static func supplyCost(in area:String)->Int {area == "start" ? 8:deepCoves.contains(area) ? 12:10}
    static func objects(in area:String)->[Object] {
        guard let index=FirstReef.destinations.firstIndex(where:{$0.id == area}) else{return []}
        let node=FirstReef.node(area),passage=(index*3+2)%4,prize=(passage+2)%4
        var objects = (0..<4).map {slot in
            let find:Find
            if SecondReef.clueObjectIDs.contains("\(area):\(slot)") {find = .clue}
            else if "\(area):\(slot)" == SecondReef.baileyObjectID {find = .bailey}
            else if slot == passage {find = .passage}
            else if slot == prize {
                if node.kind == .food {find = .food}
                else if node.kind == .treasure {find = .treasure}
                else if area == "home" {find = .home}
                else if area == "start" {find = .hint}
                else if area == "lower" {find = .lives}
                else if area == "north" {find = .lighter}
                else if ["south","ribbon-cove","shell-shelf","fin-lookout","dead-end"].contains(area) {find = index.isMultiple(of:2) ? .hint:.lighter}
                else {find = .coral}
            } else {find = .coral}
            let barrier:[ReefBumper.Kind]=[.kelp,.sand,.enemy]
            let cost:Int
            switch find {
            case .passage: cost = node.kind == .clearance ? node.glowCost : passageCosts[area] ?? 16
            case .treasure: cost = node.glowCost
            case .food: cost = snackCosts[area] ?? 22
            case .home: cost = 20
            case .bailey: cost = 20
            case .clue: cost = 0
            case .coral: cost = deepCoves.contains(area) ? 10:8
            default: cost = supplyCost(in:area)
            }
            let barrierKind:ReefBumper.Kind
            if find == .bailey {
                barrierKind = .kelp
            } else if find == .clue {
                barrierKind = .kelp
            } else if find == .home && area == "home" {
                barrierKind = .sand
            } else {
                barrierKind = (find == .treasure || find == .passage && node.kind == .clearance)
                    ? node.barrierKind ?? .kelp : barrier[(index+slot)%3]
            }
            return Object(area:area,slot:slot,find:find,barrier:barrierKind,baseCost:cost)
        }
        if supplyAreas.contains(area) {objects.append(.init(area:area,slot:4,find:.hint,barrier:.sand,baseCost:supplyCost(in:area)))}
        return objects
    }
    static func isComplete(_ area:String,in state:FirstReefProgress)->Bool {
        let objects=objects(in:area)
        guard !objects.isEmpty,let found=state.coveSearches else{return false}
        return objects.allSatisfy {found.contains($0.id)}
    }
    enum ExitEdge:String,CaseIterable {
        case top,bottom,left,right
        var angle:Double {switch self {case .top:0;case .bottom:Double.pi;case .left:-Double.pi/2;case .right:Double.pi/2}}
    }
    static func exitEdge(to destination:FirstReef.Destination,from area:String)->ExitEdge {
        let delta=destination.point-FirstReef.node(area).point
        if abs(delta.y)>=abs(delta.x) {return delta.y<0 ? .top:.bottom}
        return delta.x<0 ? .left:.right
    }
    static func exitBearing(to destination:FirstReef.Destination,from area:String)->Double {
        let delta=destination.point-FirstReef.node(area).point
        return atan2(delta.x,-delta.y)
    }
    static func exitDirectionName(to destination:FirstReef.Destination,from area:String)->String {
        let names=["up","up and right","right","down and right","down","down and left","left","up and left"]
        let step=Int((exitBearing(to:destination,from:area) / (.pi/4)).rounded())
        return names[(step+8)%8]
    }
    static func objectPoint(_ slot:Int,in area:String,width:Double,height:Double)->ReefPoint {
        if slot == 4,area == "home" {return .init(x:width*0.82,y:height*0.48)}
        let y=slot == 0 ? max(height*0.29,min(206,height*0.38)):height*([0.29,0.30,0.69,0.69,0.42][slot])
        return .init(x:width*([0.24,0.76,0.24,0.76,0.5][slot]),y:y)
    }
    static func exitPoint(to destination:FirstReef.Destination,from area:String,exits:[FirstReef.Destination],width:Double,height:Double,contentHeight:Double?=nil)->ReefPoint {
        exitLayout(from:area,exits:exits,width:width,height:height,contentHeight:contentHeight)[destination.id] ?? .init(x:width/2,y:height-44)
    }
    static func exitLayout(from area:String,exits:[FirstReef.Destination],width:Double,height:Double,contentHeight:Double?=nil)->[String:ReefPoint] {
        let center=ReefPoint(x:width/2,y:height/2),rx=max(1,width/2-48),ry=max(1,height/2-44)
        struct Choice {let id:String;let candidates:[ReefPoint];let fallback:[ReefPoint];let target:ReefPoint}
        var perimeter:[ReefPoint]=[]
        for x in stride(from:158.0,through:width-48,by:4) {perimeter.append(.init(x:x,y:44))}
        for x in stride(from:48.0,through:width-48,by:4) {perimeter.append(.init(x:x,y:height-44))}
        for y in stride(from:178.0,through:height-44,by:4) {perimeter.append(.init(x:48,y:y))}
        for y in stride(from:44.0,through:height-44,by:4) {perimeter.append(.init(x:width-48,y:y))}
        if school(in: area) != nil {
            let entrance = schoolPoint(width: width, height: height)
            perimeter.removeAll { abs($0.x - entrance.x) < min(52, width * 0.125) + 66 && abs($0.y - entrance.y) < 82 }
        }
        let localObjects=objects(in:area)
        let clearPerimeter=perimeter.filter {p in
            localObjects.allSatisfy {object in
                let q=objectPoint(object.slot,in:area,width:width,height:contentHeight ?? height)
                // Reserve the visible price/chest, in addition to other exit labels.
                let dx=abs(p.x-q.x),dy=abs(p.y-(q.y+(object.isChest ? 8:0)))
                return dx >= (object.isChest ? 94:102) || dy >= (object.isChest ? 75:71)
            }
        }
        var choices:[Choice]=[]
        for destination in exits {
            var delta=destination.point-FirstReef.node(area).point
            // Put the World 2 sign on the right side of PuffPuff's home cove,
            // keeping its route clear of the cottage on the lower-left island.
            if area == "home", destination.id == "w2-entry" {delta.y=0}
            let span=max(1,max(abs(delta.x),abs(delta.y)))
            let target=center+ReefPoint(x:delta.x/span*rx,y:delta.y/span*ry)
            func correctSide(_ p:ReefPoint)->Bool {
                (abs(delta.x)/span<0.2 || (p.x-center.x)*delta.x>0)
                    && (abs(delta.y)/span<0.2 || (p.y-center.y)*delta.y>0)
            }
            var candidates=clearPerimeter.filter(correctSide)
            if candidates.isEmpty {candidates=perimeter.filter(correctSide)}
            candidates.sort {($0-target).length < ($1-target).length}
            let fallback=perimeter.filter(correctSide).sorted {($0-target).length < ($1-target).length}
            choices.append(Choice(id:destination.id,candidates:candidates,fallback:fallback,target:target))
        }
        choices.sort {a,b in
            if a.candidates.count == b.candidates.count {return a.id < b.id}
            return a.candidates.count < b.candidates.count
        }
        var result:[String:ReefPoint]=[:]
        for choice in choices {
            var point=choice.candidates.first ?? choice.target
            for candidate in choice.candidates+choice.fallback {
                let clear=result.values.allSatisfy {other in
                    abs(candidate.x-other.x)>=98 || abs(candidate.y-other.y)>=82
                }
                if clear {point=candidate;break}
            }
            result[choice.id]=point
        }
        return result
    }

    /// Both halves of a connection meet at the same world-space point.
    static func travelStep(from:ReefPoint,to:ReefPoint,size:ReefPoint)->ReefPoint {
        let delta=to-from,span=max(1,max(abs(delta.x),abs(delta.y)))
        return .init(x:delta.x/span*size.x,y:delta.y/span*size.y)
    }
    static func routeSeam(from:ReefPoint,to:ReefPoint,size:ReefPoint)->ReefPoint {
        size*0.5+travelStep(from:from,to:to,size:size)*0.5
    }
    static func mapOffset(_ proposed:ReefPoint,size:ReefPoint,bottomInset:Double)->ReefPoint {
        .init(x:min(max(0,size.x-112),max(0,proposed.x)),
              y:min(max(0,size.y-bottomInset-136),max(0,proposed.y)))
    }
    static func mapCorner(_ proposed:ReefPoint,size:ReefPoint,bottomInset:Double)->ReefPoint {
        let maxX=max(0,size.x-112),maxY=max(0,size.y-bottomInset-136)
        let target=mapOffset(proposed,size:size,bottomInset:bottomInset)
        let corners=[ReefPoint(x:0,y:0),ReefPoint(x:maxX,y:0),
                     ReefPoint(x:0,y:maxY),ReefPoint(x:maxX,y:maxY)]
        return corners.min {($0-target).length < ($1-target).length} ?? .init(x:0,y:0)
    }
    struct TravelFrame {
        let oldOffset:ReefPoint
        let newOffset:ReefPoint
        let fish:ReefPoint
        let progress:Double
    }
    /// Fish and camera share world coordinates: no pose swap at the cove boundary.
    static func travelFrame(from:ReefPoint,to:ReefPoint,start:ReefPoint,size:ReefPoint,fraction:Double)->TravelFrame {
        func ease(_ value:Double)->Double {let t=min(1,max(0,value));return t*t*(3-2*t)}
        let step=travelStep(from:from,to:to,size:size)
        let swim=ease(fraction),camera=ease((fraction-0.20)/0.60)
        let origin=ReefPoint(x:start.x*size.x,y:start.y*size.y)
        let destination=step+ReefPoint(x:size.x*0.5,y:size.y*0.51)
        return .init(oldOffset:step * -camera,newOffset:step * (1-camera),
                     fish:origin+(destination-origin)*swim-step*camera,progress:swim)
    }
    static var allIDs:Set<String> {Set(FirstReef.destinations.flatMap{objects(in:$0.id).map(\.id)})}
    static func passageOpen(_ area:String,in state:FirstReefProgress)->Bool {
        guard let searches=state.coveSearches else {
            let node=FirstReef.node(area)
            return node.kind == .clearance ? state.cleared.contains(area):node.kind == .treasure ? state.treasures.contains(area):true
        }
        return objects(in:area).contains {$0.find == .passage && searches.contains($0.id)}
    }
    static func migrate(_ state:FirstReefProgress)->FirstReefProgress {
        guard state.coveSearches == nil else{return state}
        var result=state,opened=Set<String>()
        // Preserve every discovered route and all previously earned objects.
        for area in state.visited ?? ["start"] {
            for object in objects(in:area) {
                if object.find == .passage && passageOpen(area,in:state) || object.find == .food && state.food.contains(area) || object.find == .treasure && state.treasures.contains(area) {
                    opened.insert(object.id)
                }
            }
        }
        result.coveSearches=opened
        return result
    }
    static func uncover(_ object:Object,from state:FirstReefProgress)->ReefJourney? {
        guard state.location == object.area,
              objects(in:object.area).contains(where:{$0.id == object.id}),
              !(state.coveSearches ?? []).contains(object.id) else{return nil}
        var next=state
        next.coveSearches=(state.coveSearches ?? []).union([object.id])
        if let prize=object.clearingReward {
            var rewards=state.clearingRewards ?? [:];rewards[object.id]=prize
            next.clearingRewards=rewards
        }
        var clearance:String?
        switch object.find {
        case .food:next.food.insert(object.area)
        case .home:next.bubbaRescued=true
        case .treasure:next.treasures.insert(object.area);clearance=object.area
        case .passage:
            if FirstReef.node(object.area).kind == .clearance {next.cleared.insert(object.area);clearance=object.area}
        case .clue,.bailey:break
        default:break
        }
        // Gardens and the restored home are the only requirements; chests and home furnishings are optional.
        if next.food.count == FirstReef.food.count && next.hasRestoredHome { next.completed=true; next.nextWorldUnlocked=true }
        let frames=[ReefFlightFrame(time:0,position:state.position,food:state.food,treasures:state.treasures),
                    .init(time:0.55,position:state.position,food:next.food,treasures:next.treasures)]
        return .init(puttBegins:nil,clearedObstacle:clearance,frames:frames,outcome:next,
                     newTreasures:next.treasures.subtracting(state.treasures),coveDiscovery:object.id,discoveryText:object.result)
    }
}
