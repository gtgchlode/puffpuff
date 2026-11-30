import SwiftUI

/// This chart contains reached places only. It never uses visibleIDs, which
/// also includes the next unexplored choices, or the golf renderer's full course.
struct ReefExploredChart {
    let nodes: [FirstReef.Destination]
    let lanes: [FirstReef.Lane]
    let bounds: CGRect
    let worldID: Int

    init(progress: FirstReefProgress, position: ReefPoint, includeHomeTarget: Bool = false) {
        worldID = SecondReef.contains(progress.location ?? "start") ? 2:1
        let visited = progress.visited ?? ["start"]
        let worldOneIDs=Set(FirstReef.destinations.map(\.id).filter{!SecondReef.contains($0)})
        let worldIDs=worldID == 2 ? SecondReef.destinationIDs :
            worldOneIDs.union(progress.completed ? ["w2-entry"]:[])
        var reached=Set(visited).intersection(worldIDs)
        if worldID == 1 && (progress.hasLocatedHome || includeHomeTarget) {reached.insert("home")}
        if worldID == 2 {reached.insert("w2-entry")}
        if worldID == 1 && progress.completed {reached.insert("w2-entry")}
        nodes = FirstReef.destinations.filter { reached.contains($0.id) }
        lanes = FirstReef.activeLanes(progress).filter {
            worldIDs.contains($0.a) && worldIDs.contains($0.b) && reached.contains($0.a) && reached.contains($0.b)
        }
        let points = nodes.map(\.point) + lanes.flatMap(\.points) + [position]
        let minX = points.map(\.x).min() ?? position.x
        let maxX = points.map(\.x).max() ?? position.x
        let minY = points.map(\.y).min() ?? position.y
        let maxY = points.map(\.y).max() ?? position.y
        let width = max(140, maxX - minX + 70)
        let height = max(160, maxY - minY + 80)
        bounds = CGRect(x: (minX + maxX - width) / 2, y: (minY + maxY - height) / 2,
                        width: width, height: height)
    }

    func point(_ point: ReefPoint, in size: CGSize) -> CGPoint {
        let scale = min(size.width / bounds.width, size.height / bounds.height)
        return CGPoint(x: size.width / 2 + (point.x - bounds.midX) * scale,
                       y: size.height / 2 + (point.y - bounds.midY) * scale)
    }
}

struct ReefExploredMap: View {
    let progress: FirstReefProgress
    var position: ReefPoint? = nil
    var compact = false
    var selectedID: String? = nil
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let mapPosition = position ?? progress.position
            let chart = ReefExploredChart(progress: progress, position: mapPosition, includeHomeTarget: !compact)
            ZStack {
            Canvas { context, size in
            for lane in chart.lanes {
                let lit = ReefLight.isLit(lane.a, in: progress) && ReefLight.isLit(lane.b, in: progress)
                var path = Path()
                path.move(to: chart.point(lane.points[0], in: size))
                for point in lane.points.dropFirst() { path.addLine(to: chart.point(point, in: size)) }
                context.stroke(path, with: .color(ReefTheme.bone.opacity(0.3)), style: .init(lineWidth: compact ? 10 : 30, lineCap: .round, lineJoin: .round))
                context.stroke(path, with: .color(lit ? ReefTheme.sand : Color(hex: 0x143139)), style: .init(lineWidth: compact ? 7 : 24, lineCap: .round, lineJoin: .round))
                context.stroke(path, with: .color(lit ? ReefTheme.cyan.opacity(0.48) : Color(hex: 0x09232C)), style: .init(lineWidth: compact ? 3 : 13, lineCap: .round, lineJoin: .round))
                if !compact && lit {
                    context.stroke(path, with: .color(ReefTheme.glint.opacity(0.85)), style: .init(lineWidth: 1.2, lineCap: .round, dash: [1, 7]))
                }
            }
            for node in chart.nodes {
                let lit = ReefLight.isLit(node.id, in: progress)
                let point = chart.point(node.point, in: size)
                let radius = compact ? 3.5 : 14.0
                let island = SeaGlassShape(seed: Double(node.id.count)).path(in: CGRect(x: point.x - radius * 1.6, y: point.y - radius * 1.6, width: radius * 3.2, height: radius * 3.2))
                if lit && !compact {
                    context.fill(circle(point, 28), with: .radialGradient(Gradient(colors: [ReefTheme.honey.opacity(0.4), .clear]), center: point, startRadius: 6, endRadius: 28))
                }
                context.fill(island, with: .color(lit ? ReefTheme.glass : Color(hex: 0x102F38)))
                if compact {
                    if node.id == "w2-entry" {
                        worldSignMarker(in:context,at:point,worldID:chart.worldID,compact:true)
                    } else {
                        let color = node.kind == .treasure ? ReefTheme.gold : node.kind == .food ? ReefTheme.coral : ReefTheme.cyan
                        context.fill(circle(point, radius), with: .color(lit ? color : Color(hex: 0x4B6C73)))
                    }
                } else {
                    var symbol = context; symbol.opacity = lit ? 1 : 0.38
                    landmark(node, at: point, in: symbol)
                    if selectedID == node.id {
                        context.stroke(circle(point, 23), with: .color(ReefTheme.gold), style: .init(lineWidth: 1.5, dash: [2, 4]))
                    }
                }
            }
            for node in chart.nodes where ReefCove.school(in: node.id)?.isDiscovered(in: progress) == true {
                let point = chart.point(node.point, in: size)
                let badge = CGPoint(x: point.x + (compact ? 8 : 19), y: point.y + (compact ? 7 : 17))
                context.fill(circle(badge, compact ? 5 : 11), with: .color(ReefTheme.sand))
                context.draw(Text(Image(systemName: "book.closed.fill"))
                    .font(.system(size: compact ? 6 : 12, weight: .bold)).foregroundColor(ReefTheme.ink), at: badge)
            }
            let here = chart.point(mapPosition, in: size)
            let fishSize=compact ? 26.0:58.0
            context.fill(circle(here,compact ? 12:27),with:.radialGradient(Gradient(colors:[ReefTheme.honey.opacity(0.7),.clear]),center:here,startRadius:0,endRadius:compact ? 14:30))
            var fish=context;fish.translateBy(x:here.x-fishSize*173/320,y:here.y-fishSize*144/320)
            PipRenderer.drawPose(in:fish,size:.init(width:fishSize,height:fishSize*270/320),time:0,inflation:0,joy:1)
            if !compact {
                for node in chart.nodes where ReefCove.isComplete(node.id,in:progress) {
                    let p=chart.point(node.point,in:size)
                    ReefClearArt.checkbox(in:context,at:.init(x:p.x+20,y:p.y-19),size:20)
                }
            }
            }
            if !compact,progress.hasFoundBailey,
               let bailey=chart.nodes.first(where:{$0.id == SecondReef.baileyHollowID}) {
                TimelineView(.animation(minimumInterval:1.0/20,paused:reduceMotion)) { clock in
                    ReefFriendSprite(character:.bailey,width:38,
                                     time:clock.date.timeIntervalSinceReferenceDate
                                        .truncatingRemainder(dividingBy:48)*1000,
                                     moving:!reduceMotion,seed:0)
                        .position(chart.point(bailey.point,in:geometry.size))
                }
            }
            }
        }
        .accessibilityHidden(true)
    }

    private func circle(_ point: CGPoint, _ radius: Double) -> Path {
        Path(ellipseIn: CGRect(x: point.x - radius, y: point.y - radius, width: radius * 2, height: radius * 2))
    }

    private func landmark(_ node: FirstReef.Destination, at point: CGPoint, in c: GraphicsContext) {
        switch node.kind {
        case .treasure:
            let found = progress.treasures.contains(node.id)
            let asset = node.chestArt(open: found)
            TrailArt.draw(asset, in: c, at: point, size: 42)
        case .food:
            ReefQuestArt.coral(.rosyFan,in:c,at:.init(x:point.x,y:point.y),size:36,time:0,seed:0,moving:false,light:progress.food.contains(node.id) ? 1:0)
        case .clearance:
            if progress.cleared.contains(node.id) {
                c.fill(circle(point,5),with:.color(ReefTheme.cyan))
                c.stroke(Path(ellipseIn:CGRect(x:point.x-10,y:point.y-5,width:20,height:10)),
                         with:.color(ReefTheme.glint),lineWidth:1.5)
            } else {
                let asset: TrailArt.Asset = node.barrierKind == .kelp ? .kelpForest : node.barrierKind == .sand ? .sandpit : .enemySchool
                TrailArt.draw(asset, in: c, at: point, size: 44)
            }
        case .home:
            if progress.hasLocatedHome {
                CoralHomeArt.draw(in:c,at:.init(x:point.x,y:point.y+7),scale:0.15,open:true)
            } else {
                ReefRestorationArt.homeMarker(in:c,at:point,size:30,located:false,restored:false)
            }
        case .path:
            if node.id == "w2-entry" {
                worldSignMarker(in:c,at:point,worldID:chartWorldID,compact:false)
            } else if node.id == SecondReef.baileyHollowID {
                if !progress.hasFoundBailey {
                    c.draw(Text(Image(systemName:"fish.fill"))
                        .font(.system(size:compact ? 10:24,weight:.semibold))
                        .foregroundColor(ReefTheme.coral),at:point)
                }
                if progress.hasFoundBailey {
                    c.draw(Text(Image(systemName:"checkmark.circle.fill"))
                        .font(.system(size:compact ? 8:17,weight:.bold))
                        .foregroundColor(ReefTheme.gold),at:.init(x:point.x+12,y:point.y-12))
                } else if !compact {
                    c.draw(Text("?").font(.custom("ChalkboardSE-Bold",size:17))
                        .foregroundColor(ReefTheme.gold),at:.init(x:point.x+13,y:point.y-13))
                }
            } else {
                c.fill(circle(point, 4), with: .color(ReefTheme.cyan))
            }
        }
    }

    private var chartWorldID:Int {SecondReef.contains(progress.location ?? "start") ? 2:1}

    private func worldSignMarker(in c:GraphicsContext,at point:CGPoint,worldID:Int,compact:Bool) {
        let label=worldID == 1 ? "HIDDEN REEF":"FADED GARDEN"
        let frame=compact
            ? CGRect(x:point.x-10,y:point.y-9,width:20,height:15)
            : CGRect(x:point.x-42,y:point.y-31,width:84,height:60)
        let image=c.resolve(Image(compact ? "WorldSwitchSign":"WorldSwitchSignRoomy"))
        c.draw(image,in:frame)
        let labelY=frame.minY+frame.height*(compact ? 0.375:0.384)
        c.draw(Text(compact ? (worldID == 1 ? "2":"1"):label)
            .font(.system(size:compact ? 6:8,weight:.heavy,design:.rounded))
            .foregroundColor(Color(hex:0x3D2B1D)),at:.init(x:point.x,y:labelY))
    }
}

struct ReefMiniMap: View {
    let progress: FirstReefProgress
    let position: ReefPoint
    let onExpand: () -> Void

    var body: some View {
        Button(action: onExpand) {
            ReefExploredMap(progress: progress, position: position, compact: true)
                .padding(.horizontal, 14).padding(.vertical, 21)
                .frame(width: 96, height: 120)
                .background(FoldedReefMapPaper())
                .overlay(alignment: .bottomTrailing) {
                    Image(systemName: "arrow.up.left.and.arrow.down.right")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundStyle(ReefTheme.ink)
                        .padding(5).background(Circle().fill(ReefTheme.sand))
                        .padding(6)
                }
        }
        .buttonStyle(ReefButtonStyle(kind: .navigation))
        .accessibilityLabel("Expand explored reef map")
        .accessibilityValue("\(ReefQuestView.areaName(progress.location ?? "start")), \(progress.visited?.count ?? 1) explored areas")
    }
}

/// A small nautical chart: the zigzag silhouette and creases read as paper.
private struct FoldedReefMapPaper: View {
    var body: some View {
        Canvas { c, size in
            func point(_ x: Double, _ y: Double) -> CGPoint { .init(x: x * size.width, y: y * size.height) }
            var outline = Path()
            outline.move(to: point(0.05, 0.14))
            outline.addLine(to: point(0.34, 0.06))
            outline.addLine(to: point(0.65, 0.14))
            outline.addLine(to: point(0.95, 0.06))
            outline.addQuadCurve(to: point(0.94, 0.87), control: point(0.92, 0.47))
            outline.addLine(to: point(0.65, 0.95))
            outline.addLine(to: point(0.34, 0.87))
            outline.addLine(to: point(0.05, 0.95))
            outline.addQuadCurve(to: point(0.05, 0.14), control: point(0.08, 0.53))
            outline.closeSubpath()
            c.addFilter(.shadow(color: ReefTheme.abyss.opacity(0.35), radius: 2, y: 3))
            c.fill(outline, with: .color(Color.adaptive(light: 0xF7E8C5, dark: 0x244953)))
            c.stroke(outline, with: .color(ReefTheme.ink.opacity(0.85)), style: .init(lineWidth: 2, lineJoin: .round))
            var middle = Path()
            middle.move(to: point(0.34, 0.06)); middle.addLine(to: point(0.65, 0.14))
            middle.addLine(to: point(0.65, 0.95)); middle.addLine(to: point(0.34, 0.87)); middle.closeSubpath()
            c.fill(middle, with: .color(ReefTheme.bone.opacity(0.16)))
            for (x, top, bottom) in [(0.34, 0.07, 0.87), (0.65, 0.14, 0.94)] {
                var fold = Path(); fold.move(to: point(x, top)); fold.addLine(to: point(x, bottom))
                c.stroke(fold, with: .color(ReefTheme.gold.opacity(0.32)), style: .init(lineWidth: 1, lineCap: .round))
            }
        }.accessibilityHidden(true)
    }
}

struct ReefExploredMapSheet: View {
    let progress: FirstReefProgress
    var onEnterHouse:()->Void = {}
    var onUseWorld:(Int)->Void = {_ in}
    var onEnterSchool: () -> Void = {}
    @Environment(\.dismiss) private var dismiss
    @Environment(\.oceanTime) private var time
    @State private var selection: String?

    private var selected: String {
        if let selection {return selection}
        guard let location=progress.location else{return progress.hasLocatedHome ? "home":"start"}
        return SecondReef.contains(location) || !progress.hasLocatedHome ? location:"home"
    }
    private var currentWorldID:Int {SecondReef.contains(progress.location ?? "start") ? 2:1}
    private func worldDestination(_ id:Int)->String? {
        return switch id {case 1:"home";case 2:"w2-entry";default:nil}
    }
    private func canTravel(to id:Int)->Bool {
        guard let destination=worldDestination(id) else{return false}
        return ReefWorldPlan.worlds.contains(where:{$0.id==id && $0.built})
            && FirstReef.route(to:destination,state:progress) != nil
    }
    private var mapTitle:String {ReefWorldPlan.worlds.first(where:{$0.id==currentWorldID})?.title ?? "Sunbeam Bay"}
    private var detail: String {
        if selected == "w2-entry" {
            return currentWorldID == 1 ? "Sign to The Hidden Reef" : "Sign to The Faded Garden"
        }
        let node = FirstReef.node(selected)
        if ReefCove.isComplete(selected,in:progress) {
            return selected == progress.location ? "You are here · All clear":"All clear"
        }
        if selected == progress.location { return "You are here" }
        if node.kind == .clearance {
            return progress.cleared.contains(selected) ? node.clearanceResult : "\(node.label) · \(node.glowCost) Lumes"
        }
        switch node.kind {
        case .food: return progress.food.contains(selected) ? "Garden glowing" : "Faded garden"
        case .treasure: return progress.treasures.contains(selected) ? "Collected · \(node.treasureReward)" : "\(node.actionLabel) · \(node.glowCost) Lumes"
        case .clearance: return node.clearanceResult
        case .home: return progress.hasRestoredHome ? "PuffPuff’s home · Restored" : progress.hasLocatedHome ? "PuffPuff’s house" : "Find your home"
        case .path:
            if selected == SecondReef.baileyHollowID {return progress.hasFoundBailey ? "Bailey found" : "Search for Bailey"}
            return ReefLight.isLit(selected, in: progress) ? "Corals glowing" : "Still in shadow"
        }
    }

    var body: some View {
        ZStack {
            OceanBackdrop(time: time).ignoresSafeArea().accessibilityHidden(true)
            VStack(spacing: 8) {
                HStack {
                    Text(mapTitle).reefFont(size: 24, weight: .semibold, display: true)
                    Spacer()
                    Button { dismiss() } label: { Image(systemName: "xmark").frame(width: 44, height: 44) }
                        .buttonStyle(ReefButtonStyle(kind: .orb)).accessibilityLabel("Close reef map")
                }.padding(.horizontal, 22).padding(.top, 14)
                VStack(alignment:.leading,spacing:6) {
                    Text("WORLD ROUTES").reefFont(size:11,weight:.bold).foregroundStyle(ReefTheme.muted)
                        .padding(.horizontal,4)
                    LazyVGrid(columns:[GridItem(.flexible(),spacing:8),GridItem(.flexible(),spacing:8)],spacing:8) {
                        ForEach(ReefWorldPlan.worlds) { world in
                            let current=world.id==currentWorldID
                            let travelable=canTravel(to:world.id)
                            Button { if travelable && !current {onUseWorld(world.id)} } label: {
                                HStack(spacing:8) {
                                    Image(systemName:world.id == 1 ? "house.fill" : current ? "mappin.and.ellipse" : travelable ? "arrowshape.turn.up.right.fill":"lock.fill")
                                        .font(.system(size:14,weight:.bold)).frame(width:25,height:25)
                                        .background(Circle().fill(current ? ReefTheme.gold.opacity(0.35):travelable ? ReefTheme.cyan.opacity(0.26):ReefTheme.ink.opacity(0.08)))
                                    VStack(alignment:.leading,spacing:1) {
                                        Text("World \(world.id)").reefFont(size:11,weight:.bold)
                                        Text(world.title).reefFont(size:12,weight:.semibold).lineLimit(1).minimumScaleFactor(0.78)
                                    }
                                    Spacer(minLength:2)
                                    Text(current ? "HERE" : travelable ? "GO":"SEALED")
                                        .reefFont(size:9,weight:.bold).foregroundStyle(current ? ReefTheme.gold:travelable ? ReefTheme.cyan:ReefTheme.muted)
                                }.padding(.horizontal,9).frame(maxWidth:.infinity,minHeight:46)
                                    .background(MembraneShape().fill(current ? ReefTheme.gold.opacity(0.15):ReefTheme.glass.opacity(0.78)))
                                    .overlay(MembraneShape().stroke(current ? ReefTheme.gold.opacity(0.7):ReefTheme.glint.opacity(0.35),lineWidth:1))
                            }
                            .buttonStyle(ReefButtonStyle(kind:.navigation))
                            .disabled(!travelable || current)
                            .accessibilityLabel("World \(world.id), \(world.title)")
                            .accessibilityValue(current ? "Current world" : travelable ? "Route available":"Route sealed")
                        }
                    }
                }.padding(.horizontal,22)
                if let school = ReefCove.school(forWorld: currentWorldID),
                   school.isDiscovered(in: progress) {
                    Button(action: onEnterSchool) {
                        Label(school.title, systemImage: "book.closed.fill")
                            .reefFont(size: 16, weight: .semibold).frame(maxWidth: .infinity, minHeight: 36)
                    }.buttonStyle(ReefButtonStyle(kind: .quiet)).padding(.horizontal, 22)
                        .accessibilityHint("Visit the school for free Glow strategy lessons.")
                }
                GeometryReader { geometry in
                    let size = geometry.size
                    let chart = ReefExploredChart(progress: progress, position: progress.position, includeHomeTarget: true)
                    ZStack {
                        ReefExploredMap(progress: progress, selectedID: selected)
                        ForEach(chart.nodes) { node in
                            Button { selection = node.id } label: {
                                Color.clear.frame(width:node.id == "w2-entry" ? 84:44,
                                                  height:node.id == "w2-entry" ? 56:44).contentShape(Circle())
                            }
                                .buttonStyle(ReefButtonStyle(kind: .navigation))
                                .position(chart.point(node.point, in: size))
                                .accessibilityLabel(ReefQuestView.areaName(node.id) + (ReefCove.school(in: node.id).map { $0.isDiscovered(in: progress) ? ", " + $0.title : "" } ?? ""))
                                .accessibilityValue([node.id == progress.location ? "You are here":"Explored",
                                                     ReefCove.isComplete(node.id,in:progress) ? "All clear":nil].compactMap{$0}.joined(separator:", "))
                                .accessibilityAddTraits(node.id == selected ? [.isSelected] : [])
                        }
                    }
                }.padding(.horizontal, 24)
                VStack(spacing: 8) {
                    VStack(spacing: 3) {
                        Text(selected == "w2-entry" ? "World sign" : ReefQuestView.areaName(selected)).reefFont(size: 19, weight: .semibold)
                        Text(detail).reefFont(size: 12).foregroundStyle(ReefTheme.muted)
                    }.frame(minHeight: 44)
                    if selected == "home" && progress.hasLocatedHome {
                        Button(action:onEnterHouse) {
                            Label("Go inside",systemImage:"house.fill")
                                .frame(maxWidth:.infinity).frame(minHeight:48)
                        }
                        .buttonStyle(ReefButtonStyle(filled:true,kind:.action))
                        .padding(.horizontal,24)
                        .accessibilityHint("Enter PuffPuff’s house.")
                    }
                }.padding(.bottom, 12)
            }.frame(maxWidth: 480)
        }.foregroundStyle(ReefTheme.ink)
        #if os(macOS)
        .frame(minWidth: 380, idealWidth: 440, minHeight: 620, idealHeight: 720)
        #endif
    }
}


/// A compact version of the Trail chart, used to return from Bloom.
struct ReefTrailReturnButton: View {
    let progress: FirstReefProgress
    let action: () -> Void
    var body: some View {
        Button(action: action) {
            ReefExploredMap(progress: progress, compact: true)
                .padding(.horizontal, 7).padding(.vertical, 8)
                .frame(width: 44, height: 44)
                .background(FoldedReefMapPaper())
        }
        .buttonStyle(ReefButtonStyle(kind: .navigation))
        .accessibilityLabel("Back to trail")
        .accessibilityHint("Your Glow board is saved.")
    }
}
