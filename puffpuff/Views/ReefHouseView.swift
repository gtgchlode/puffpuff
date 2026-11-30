import SwiftUI

/// The room camera and swimming are presentation state; owned furniture arrangements save atomically.
struct ReefHouseView:View {
    init(startInside:Bool=false,baileyVisiting:Bool=false) {
        _inside=State(initialValue:startInside)
        _baileyVisiting=State(initialValue:baileyVisiting)
    }
    @Environment(ReefStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @State private var inside=false
    @State private var baileyVisiting=false
    @State private var entering=false
    @State private var approaching=false
    @State private var decorating=false
    @State private var showShop=false
    @State private var shopLockedNotice=false
    @State private var selected:ReefHomeItem?
    @State private var moving:ReefHomeItem?
    @State private var draft:ReefHomePlacement?
    @State private var holdingFurniture=false
    @State private var dragOrigin:ReefHomePlacement?
    @State private var bed=ReefHomeBed()
    @State private var puffed=false
    @State private var puffTouch:Date?
    @State private var notice:String?
    @State private var camera=HouseCamera(center:.init(x:0.5,y:0.56),zoom:1.45)
    @State private var cameraFrom=HouseCamera()
    @State private var cameraBegan=Date.distantPast
    @State private var cameraDuration=0.0
    @State private var panStart:HouseCamera?
    @State private var pinchStart:HouseCamera?
    @State private var swimFrom=ReefPoint(x:0.50,y:0.73)
    @State private var swimTo=ReefPoint(x:0.50,y:0.73)
    @State private var swimBegan=Date()
    @State private var swimDuration=0.0
    @State private var lastTouch=Date()
    @State private var facing=1.0
    @State private var activity:ReefHomeItem?
    @State private var idleStep=0
    @State private var baileySwim=ReefGuestSwim(seed:UInt64.random(in:1...UInt64.max))
    private var owned:Set<String> {(store.progress.firstReef.homeDecorations ?? []).union(ReefHomeItem.builtInItems.map(\.id))}
    private var room:ReefHomeRoom {store.progress.firstReef.furnishedRoom}
    private var guestCanWander:Bool {
        inside && baileyVisiting && store.progress.firstReef.hasFoundBailey
            && scenePhase == .active && !reduceMotion
    }

    var body:some View {
        GeometryReader { viewport in
            OceanScene(causticStrength:0.25) {
                VStack(spacing:8) {
                    header
                    if inside {areas}
                    GeometryReader {g in
                        TimelineView(.animation(minimumInterval:1.0/30,paused:reduceMotion || scenePhase != .active)) { clock in
                            if inside {roomScene(size:g.size,now:clock.date)}
                            else {exterior(size:g.size,time:animationTime(clock.date))}
                        }
                    }.frame(maxWidth:.infinity,maxHeight:.infinity)
                }
            }
            .overlay(alignment:.bottom) {
                if inside,let notice,!decorating,selected == nil,moving == nil {
                    Text(notice).reefFont(size:15).padding(14)
                        .background(ReefTheme.glass.opacity(0.96)).padding(16)
                        .onTapGesture {self.notice=nil}
                }
                if shopLockedNotice {
                    Text("Finish The Faded Garden to open the shop.").reefFont(size:15)
                        .multilineTextAlignment(.center).padding(18)
                        .background(ReefTheme.glass.opacity(0.96)).padding(16)
                        .onTapGesture {shopLockedNotice=false}
                }
            }
            .safeAreaInset(edge:.bottom,spacing:0) {
                if inside && !holdingFurniture && (decorating || selected != nil || moving != nil) {
                    furnitureTray(maxHeight:min(300,max(150,viewport.size.height*0.37)))
                }
            }
        }
        #if os(macOS)
        .frame(minWidth:420,idealWidth:520,minHeight:650,idealHeight:760)
        #endif
        .foregroundStyle(ReefTheme.ink)
        .onChange(of:scenePhase) {_,phase in if phase != .active {settleSwim();lastTouch=Date()} }
        .onChange(of:reduceMotion) {_,_ in settleSwim()}
        .task(id:entering) {
            guard entering else{return}
            do {
                try await Task.sleep(for:.seconds(reduceMotion ? 0.01:0.85))
                guard !Task.isCancelled else{return}
                inside=true;entering=false;approaching=false
                swimFrom = .init(x:0.50,y:0.79);swimTo=swimFrom
                swim(to:.init(x:0.50,y:0.64))
            } catch {}
        }
        .task(id:puffTouch) {
            guard puffTouch != nil else{return}
            do {
                try await Task.sleep(for:.seconds(1))
                guard !Task.isCancelled else{return}
                puffed=false
            } catch {}
        }
        .task(id:shopLockedNotice) {
            guard shopLockedNotice else{return}
            do {try await Task.sleep(for:.seconds(5));guard !Task.isCancelled else{return};shopLockedNotice=false} catch {}
        }
        .task(id:inside) {
            guard inside else{return}
            while !Task.isCancelled {
                do {try await Task.sleep(for:.seconds(4))} catch {return}
                guard scenePhase == .active,!reduceMotion,!decorating,selected == nil,moving == nil else {continue}
                let now=Date()
                guard activity != .shellSeat,now.timeIntervalSince(lastTouch)>7 else {continue}
                let stops=[ReefPoint(x:-0.12,y:0.06),.init(x:0.11,y:-0.04),.init(x:0.07,y:0.10),.init(x:-0.08,y:-0.08)]
                let offset=stops[idleStep%stops.count];idleStep+=1
                swim(to:HouseCamera.swimPoint(camera.center+offset),touch:false)
            }
        }
        .task(id:guestCanWander) {
            guard guestCanWander else {
                baileySwim.settle(at:Date().timeIntervalSinceReferenceDate)
                bed.release(.friend("bailey"))
                return
            }
            bed.release(.friend("bailey"))
            baileySwim.resume(at:Date().timeIntervalSinceReferenceDate)
            while !Task.isCancelled {
                let bedPosition=moving == .shellSeat ? nil:room.placement(for:.shellSeat)?.position
                let bedPoint=bedPosition.map {CGPoint(x:$0.x,y:$0.y+0.025)}
                var reservation=bed
                let delay=baileySwim.advance(at:Date().timeIntervalSinceReferenceDate,bedPoint:bedPoint,bed:&reservation)
                bed=reservation
                do {try await Task.sleep(for:.seconds(delay))} catch {return}
                guard !Task.isCancelled,guestCanWander else{return}
            }
        }
    }

    private var header:some View {
        VStack(spacing:6) {
            HStack(spacing:12) {
                Button(action:enterOrLeave) {
                    HStack(spacing:6) {
                        HouseControlIcon(inside ? .leaveHome:.enterHome,size:32)
                        Text(inside ? "Leave":"Go inside").reefFont(size:13,weight:.semibold).lineLimit(1).fixedSize(horizontal:true,vertical:false)
                    }
                    .padding(.horizontal,9).frame(minHeight:44)
                    .background(MembraneSurface(tint:ReefTheme.cyan,intensity:0.8,round:true))
                }.buttonStyle(.plain)
                    .accessibilityLabel(inside ? "Leave the house":"Go inside").disabled(entering)
                Spacer(minLength:4)
                Button {dismiss()} label: {
                    Image(systemName:"map").frame(width:44,height:44)
                        .background(MembraneSurface(tint:ReefTheme.cyan,intensity:0.65,round:true))
                }.buttonStyle(.plain).accessibilityLabel("Back to reef map")
            }
            if inside {
                HStack(spacing:12) {
                    Spacer(minLength:0)
                    Button {toggleShelf(shop:false)} label: {HouseControlIcon(.homeFurniture)}
                        .accessibilityLabel("Your furniture").accessibilityAddTraits(decorating && !showShop ? .isSelected:[])
                    Button {toggleShelf(shop:true)} label: {
                        HouseControlIcon(.homeShop).saturation(store.isHomeShopUnlocked ? 1:0)
                            .opacity(store.isHomeShopUnlocked ? 1:0.55)
                            .overlay(alignment:.bottomTrailing) {
                                if !store.isHomeShopUnlocked {Image(systemName:"lock.fill").font(.system(size:13,weight:.bold)).foregroundStyle(ReefTheme.ink)}
                            }
                    }.accessibilityLabel(store.isHomeShopUnlocked ? "Furniture shop":"Furniture shop, locked until World 1 is complete")
                    Spacer(minLength:0)
                }
            }
        }.buttonStyle(ReefButtonStyle(kind:.quiet)).padding(.horizontal,16).padding(.top,14)
            .accessibilityElement(children:.contain).accessibilityLabel("PuffPuff’s house")
    }
    private var areas:some View {
        HStack(spacing:5) {
            Spacer(minLength:0)
            Button {setZoom(camera.zoom/1.3)} label: {Image(systemName:"minus.magnifyingglass").frame(width:24,height:30)}
                .accessibilityLabel("Zoom out").disabled(camera.zoom<=1.01)
            Button {setZoom(camera.zoom*1.3)} label: {Image(systemName:"plus.magnifyingglass").frame(width:24,height:30)}
                .accessibilityLabel("Zoom in").disabled(camera.zoom>=2.39)
        }.buttonStyle(ReefButtonStyle(kind:.quiet)).padding(.horizontal,16)
    }
    private func toggleShelf(shop:Bool) {
        lastTouch=Date();selected=nil;moving=nil;draft=nil;notice=nil
        if shop && !store.isHomeShopUnlocked {shopLockedNotice=true;return}
        decorating = !(decorating && showShop==shop)
        showShop=shop;shopLockedNotice=false
    }

    private func roomScene(size:CGSize,now:Date)->some View {
        let frame=visibleCamera(now).frame(size),fish=fishPosition(now),time=animationTime(now)
        return ZStack {
            Canvas {c,_ in
                var world=c;world.translateBy(x:frame.offset.x,y:frame.offset.y);world.scaleBy(x:frame.scale,y:frame.scale)
                HouseRoomArt.draw(in:world,time:time)
                for item in ReefHomeItem.drawOrder {
                    if let placement=displayPlacement(item) {
                        let center=HouseCamera.world(placement.position)
                        if item == .pearlLantern && room.lanternOn {HouseRoomArt.lampGlow(in:world,at:center,flipped:placement.flipped)}
                        var furniture=world
                        if moving == item {furniture.opacity=room.canPlace(item,at:placement.position) ? 0.82:0.42}
                        draw(item,in:furniture,at:center,size:260,time:time,flipped:placement.flipped,interaction:activity == item ? max(0,now.timeIntervalSince(swimBegan)-swimDuration):nil)
                        if item == .pearlLantern && !room.lanternOn {
                            let p=CGPoint(x:center.x+(placement.flipped ? -27:27),y:center.y-17)
                            world.fill(Path(ellipseIn:.init(x:p.x-16,y:p.y-20,width:32,height:40)),with:.color(ReefTheme.deep.opacity(0.6)))
                        }
                        if moving == item {
                            let color=room.canPlace(item,at:placement.position) ? ReefTheme.cyan:ReefTheme.coral
                            let bounds:CGRect
                            if item == .heartChandelier {
                                let ceiling=ReefHomeGeometry.ceilingY(at:placement.position.x)*820
                                bounds = .init(x:center.x-22,y:ceiling-2,width:44,height:22)
                            } else {
                                let foot=ReefHomeGeometry.footprint(for:item)
                                bounds = .init(x:center.x+(foot.offset.x-foot.radius.x)*1000,
                                               y:center.y+(foot.offset.y-foot.radius.y)*820,
                                               width:foot.radius.x*2000,height:foot.radius.y*1640)
                            }
                            world.stroke(Path(ellipseIn:bounds),with:.color(color),style:.init(lineWidth:5,dash:[5,8]))
                        }
                        if activity == .coralPlanter && item == .coralPlanter {
                            let t=now.timeIntervalSince(swimBegan)-swimDuration
                            if (0...2).contains(t) {ReefTreasureArt.bubbles(in:world,at:center,chestSize:180,elapsed:t*0.7)}
                        }
                    }
                }
                if selected != nil,!owned.contains(selected!.id),let item=selected {
                    var ghost=world;ghost.opacity=0.65
                    draw(item,in:ghost,at:HouseCamera.world(item.homePosition),size:260,time:time)
                }
                let elapsed=now.timeIntervalSince(swimBegan)
                if elapsed<swimDuration && !reduceMotion {
                    let p=HouseCamera.world(fish)
                    for i in 0..<4 {
                        let r=Double(3+i),x=p.x-facing*Double(52+i*20),y=p.y+Double(i*5)
                        world.stroke(Path(ellipseIn:.init(x:x,y:y,width:r*2,height:r*2)),with:.color(ReefTheme.glint.opacity(0.65-Double(i)*0.1)),lineWidth:2)
                    }
                }
            }.allowsHitTesting(false).accessibilityHidden(true)
            Color.clear.contentShape(Rectangle())
                .onTapGesture {p in
                    lastTouch=Date();notice=nil;shopLockedNotice=false
                    let target=frame.normalized(p)
                    if let moving {draft?.position=ReefHomeRoom.clamped(target,for:moving)}
                    else {selected=nil;swim(to:HouseCamera.swimPoint(target))}
                }
                .accessibilityLabel(moving == nil ? "Tap the room to swim. Drag to look around.":"Tap to place furniture.")
            ForEach(ReefHomeItem.drawOrder) {item in
                if let placement=displayPlacement(item),moving == nil || (holdingFurniture && moving == item) {
                    furnitureTarget(item,placement:placement,frame:frame)
                }
            }
            let resting=activity == .shellSeat && bed.occupant == .puffpuff && now.timeIntervalSince(swimBegan)>=swimDuration && !puffed
            ZStack {
                PipPoseArtwork(inflation:puffed ? 1:0,joy:1,time:time,resting:resting ? 1:0)
                    .allowsHitTesting(false).accessibilityHidden(true)
                    .animation(reduceMotion ? nil:.easeInOut(duration:puffed ? 0.22:0.45),value:puffed)
                // Hit the visible fish, not the large transparent artwork canvas.
                Color.clear.frame(width:max(44,150*frame.scale),height:max(44,(puffed ? 130:70)*frame.scale))
                    .contentShape(Ellipse()).offset(x:8*frame.scale,y:5*frame.scale)
                    .onTapGesture {puffAtHome()}
                    .accessibilityElement().accessibilityAddTraits(.isButton)
                    .accessibilityLabel(resting ? "PuffPuff sleeping in the shell bed":"PuffPuff at home")
                    .accessibilityHint("Tap to puff up.")
                    .accessibilityAction {puffAtHome()}
            }
                .frame(width:190*frame.scale,height:160*frame.scale)
                .scaleEffect(x:facing,y:1)
                .rotationEffect(.degrees(resting ? -8*facing:0))
                .animation(reduceMotion ? nil:.easeInOut(duration:0.5),value:resting)
                .position(frame.screen(fish))
                .allowsHitTesting(moving == nil)
            if resting {
                sleepBubbles(at:frame.screen(fish),facing:facing,scale:frame.scale,time:time)
            }
            if baileyVisiting && store.progress.firstReef.hasFoundBailey {
                let bailey=baileySwim.pose(at:now.timeIntervalSinceReferenceDate)
                let sleeping=baileySwim.isLyingDown(at:now.timeIntervalSinceReferenceDate)
                ReefFriendSprite(character:.bailey,width:128*frame.scale,time:time,
                                 moving:!reduceMotion,seed:1,heading:bailey.heading,effort:bailey.effort,
                                 outlineReferenceWidth:190*frame.scale,facing:bailey.facing,resting:sleeping ? 1:0)
                    .rotationEffect(.degrees(sleeping ? -8*bailey.facing:0))
                    .animation(reduceMotion ? nil:.easeInOut(duration:0.5),value:sleeping)
                    .position(frame.screen(.init(x:bailey.position.x,y:bailey.position.y)))
                    .allowsHitTesting(false)
                    .accessibilityLabel(sleeping ? "Bailey sleeping in the shell bed":"Bailey exploring the house")
                if sleeping {
                    sleepBubbles(at:frame.screen(.init(x:bailey.position.x,y:bailey.position.y)),
                                 facing:bailey.facing,scale:frame.scale,time:time,seed:0.4)
                }
            }
        }
        .coordinateSpace(name:"houseRoom")
        .clipped()
        .gesture(DragGesture(minimumDistance:8)
            .onChanged {value in
                lastTouch=Date()
                if let moving {if !holdingFurniture {draft?.position=ReefHomeRoom.clamped(frame.normalized(value.location),for:moving)};return}
                if panStart == nil {camera=visibleCamera(Date());cameraDuration=0;panStart=camera}
                if let origin=panStart {
                    let scale=origin.frame(size).scale
                    camera.center = .init(x:origin.center.x-value.translation.width/(1000*scale),y:origin.center.y-value.translation.height/(820*scale))
                    camera=camera.clamped(size)
                }
            }.onEnded {_ in panStart=nil})
        .simultaneousGesture(MagnifyGesture()
            .onChanged {value in
                guard moving == nil else{return};lastTouch=Date()
                if pinchStart == nil {camera=visibleCamera(Date());cameraDuration=0;pinchStart=camera}
                if let start=pinchStart {camera.zoom=min(2.4,max(1,start.zoom*value.magnification));camera=camera.clamped(size)}
            }.onEnded {_ in pinchStart=nil})
    }
    private func sleepBubbles(at point:CGPoint,facing:Double,scale:Double,time:Double,seed:Double=0)->some View {
        ReefSleepBubbles(time:time,moving:!reduceMotion && scenePhase == .active,seed:seed)
            .frame(width:80*scale,height:100*scale)
            .position(x:point.x+48*facing*scale,y:point.y-74*scale)
    }
    private func puffAtHome() {
        guard inside,moving == nil,scenePhase == .active else{return}
        let now=Date()
        let inBed=activity == .shellSeat && bed.occupant == .puffpuff && now.timeIntervalSince(swimBegan)>=swimDuration
        // Keep a resting fish's bed reserved: he settles back to sleep after
        // the puff. A swimming fish pauses at the location the player touched.
        if !inBed {settlePlayerSwim()}
        lastTouch=now;notice=nil;selected=nil
        puffTouch=now;puffed=true
    }
    private func displayPlacement(_ item:ReefHomeItem)->ReefHomePlacement? {
        moving == item ? draft:room.placement(for:item)
    }
    private func furnitureTray(maxHeight:Double)->some View {
        ScrollView {
            VStack(spacing:12) {
                if let moving,let draft {
                    HStack {
                        Text(moving.title).reefFont(size:18,weight:.semibold)
                        Spacer()
                        Button {self.moving=nil;self.draft=nil;notice=nil} label: {Image(systemName:"xmark").frame(width:30,height:30)}.accessibilityLabel("Cancel placement")
                    }
                    Text("Tap or drag to place.").reefFont(size:14)
                    HStack(spacing:12) {
                        Button {self.draft?.flipped.toggle()} label: {Image(systemName:"arrow.left.arrow.right").frame(width:34,height:30)}.accessibilityLabel("Flip furniture")
                        Button {commitPlacement(moving,draft)} label: {Image(systemName:"checkmark").frame(width:40,height:30)}
                            .accessibilityLabel("Place furniture")
                            .buttonStyle(ReefButtonStyle(kind:.action))
                            .disabled(!room.canPlace(moving,at:draft.position))
                    }
                    if !room.canPlace(moving,at:draft.position) {Text("A little more room here.").reefFont(size:14)}
                } else if let item=selected {
                    itemActions(item)
                } else {
                    HStack {
                        if showShop {ReefIconLabel("\(store.progress.glow)",.glow,size:24).reefFont(size:17,weight:.semibold)}
                        Spacer()
                        Button {decorating=false;notice=nil} label: {Image(systemName:"xmark").frame(width:30,height:30)}
                            .accessibilityLabel("Close furniture")
                    }
                    let items=ReefHomeItem.allCases.filter {showShop ? !$0.isBuiltIn && !owned.contains($0.id):owned.contains($0.id)}
                    if items.isEmpty && showShop {
                        HouseControlIcon(showShop ? .homeShop:.homeFurniture,size:54).opacity(0.45)
                            .accessibilityLabel(showShop ? "You own everything in this shop":"No furniture yet")
                    } else {
                        LazyVGrid(columns:[GridItem(.adaptive(minimum:84))],spacing:12) {
                            ForEach(items) {item in
                                Button {selected=item;notice=nil;lastTouch=Date();focus((room.placement(for:item)?.position ?? item.homePosition),zoom:1.5)} label: {
                                    VStack(spacing:4) {
                                        decoration(item).frame(width:74,height:74)
                                        if showShop {ReefIconLabel("\(item.cost)",.glow,size:20)}
                                    }.frame(maxWidth:.infinity).padding(6)
                                }.buttonStyle(.plain).accessibilityLabel(owned.contains(item.id) ? item.title+", owned":item.title+", \(item.cost) Lumes")
                            }
                        }
                    }
                }
                if let notice {Text(notice).reefFont(size:14).multilineTextAlignment(.center)}
            }.padding(.horizontal,22).padding(.vertical,16).frame(maxWidth:560).frame(maxWidth:.infinity)
        }.frame(maxHeight:maxHeight).fixedSize(horizontal:false,vertical:true)
            .background(ReefTheme.glass.opacity(0.97))
            .overlay(alignment:.top) {TideDivider(tint:ReefTheme.cyan).allowsHitTesting(false)}
            .buttonStyle(ReefButtonStyle(kind:.navigation))
    }
    private func itemActions(_ item:ReefHomeItem)->some View {
        VStack(spacing:12) {
            HStack {
                decoration(item).frame(width:48,height:48)
                Text(item.title).reefFont(size:19,weight:.semibold)
                Spacer()
                Button {selected=nil;notice=nil} label: {Image(systemName:"xmark").frame(width:30,height:30)}.accessibilityLabel("Close furniture actions")
            }
            if owned.contains(item.id) {
                if let placement=room.placement(for:item) {
                    HStack(spacing:12) {
                        Button {use(item,at:placement.position)} label: {
                            Image(systemName:item == .shellSeat ? "zzz":item == .pearlLantern ? "power":"hand.tap").frame(width:34,height:30)
                        }.buttonStyle(ReefButtonStyle(kind:.action))
                            .accessibilityLabel(item == .pearlLantern ? (room.lanternOn ? "Turn lantern off":"Turn lantern on"):item.useTitle)
                        Button {beginMove(item)} label: {Image(systemName:"arrow.up.and.down.and.arrow.left.and.right").frame(width:34,height:30)}.accessibilityLabel("Move furniture")
                        Button {
                            var changed=placement;changed.flipped.toggle()
                            if !store.arrangeHomeItem(item,placement:changed) {notice="Couldn't save. Try again."}
                        } label: {Image(systemName:"arrow.left.arrow.right").frame(width:34,height:30)}.accessibilityLabel("Flip furniture")
                    }
                    Button {
                        if store.arrangeHomeItem(item,placement:nil) {releaseFurniture(item);selected=nil;activity=nil}
                        else {notice="Couldn't save. Try again."}
                    } label: {HouseControlIcon(.homeFurniture,size:34)}
                        .buttonStyle(ReefButtonStyle(kind:.quiet)).accessibilityLabel("Put furniture away")
                } else {
                    Button {beginMove(item)} label: {Image(systemName:"arrow.down.to.line").frame(width:36,height:30)}
                        .buttonStyle(ReefButtonStyle(kind:.action)).accessibilityLabel("Place furniture")
                }
            } else {
                Button {
                    guard store.progress.glow>=item.cost else {notice="Play Glow for more Lumes.";return}
                    if store.buyHomeItem(item) {beginMove(item)}
                    else {notice="Couldn't save. Try again."}
                } label: {ReefIconLabel("\(item.cost)",.glow,size:25).frame(maxWidth:.infinity)}
                    .buttonStyle(ReefButtonStyle(kind:.action)).accessibilityLabel("Buy \(item.title) for \(item.cost) Lumes")
            }
        }
    }
    private func beginMove(_ item:ReefHomeItem,focusItem:Bool=true) {
        guard owned.contains(item.id) else{return}
        releaseFurniture(item)
        moving=item;decorating=focusItem;notice=nil;selected=nil
        draft=room.placement(for:item) ?? .init(position:room.firstSpace(for:item) ?? item.homePosition)
        if focusItem {focus(draft!.position,zoom:1.4)}
    }
    private func commitPlacement(_ item:ReefHomeItem,_ placement:ReefHomePlacement) {
        if store.arrangeHomeItem(item,placement:placement) {moving=nil;draft=nil;selected=nil;decorating=false;notice=nil}
        else {notice="Couldn't place it. Try again."}
    }
    private func releaseFurniture(_ item:ReefHomeItem) {
        if activity == item {settlePlayerSwim()}
        if item == .shellSeat {
            bed.release(.puffpuff);bed.release(.friend("bailey"))
            baileySwim.cancelBedVisit(at:Date().timeIntervalSinceReferenceDate)
        }
    }
    private func use(_ item:ReefHomeItem,at point:ReefPoint) {
        lastTouch=Date();notice=nil
        if item == .shellSeat,bed.occupant != nil,bed.occupant != .puffpuff {
            notice="Bailey is using the bed.";selected=nil;decorating=false;return
        }
        if item == .pearlLantern && !store.setHomeLantern(!room.lanternOn) {notice="Couldn't save. Try again.";return}
        var target=point
        if item == .shellSeat {target.y+=0.025}
        else if item == .heartChandelier {target.y+=0.09}
        else if item != .rug {target.x-=0.10;target.y+=0.035}
        swim(to:target)
        if item == .shellSeat {_ = bed.claim(.puffpuff)}
        activity=item;selected=nil;decorating=false
    }
    private func furnitureTarget(_ item:ReefHomeItem,placement:ReefHomePlacement,frame:HouseCamera.Frame)->some View {
        let width=item == .rug ? 390.0:item == .heartChandelier ? 95:180
        let height=item == .rug ? 120.0:item == .heartChandelier ? 145:200
        let hold=LongPressGesture(minimumDuration:0.45,maximumDistance:16)
            .sequenced(before:DragGesture(minimumDistance:0,coordinateSpace:.named("houseRoom")))
            .onChanged {value in
                if case .second(true,let drag)=value {
                    if !holdingFurniture {
                        holdingFurniture=true;dragOrigin=placement
                        beginMove(item,focusItem:false)
                    }
                    if let drag,let origin=dragOrigin {
                        let delta=ReefPoint(x:drag.translation.width/(1000*frame.scale),y:drag.translation.height/(820*frame.scale))
                        draft?.position=ReefHomeRoom.clamped(origin.position+delta,for:item)
                    }
                }
            }
            .onEnded {_ in
                holdingFurniture=false;dragOrigin=nil
                if let draft,moving == item,room.canPlace(item,at:draft.position) {commitPlacement(item,draft)}
            }
        return Color.clear.frame(width:max(44,width*frame.scale),height:max(44,height*frame.scale))
            .contentShape(Ellipse())
            .highPriorityGesture(hold.exclusively(before:TapGesture().onEnded {use(item,at:placement.position)}))
            .position(frame.screen(placement.position))
            .accessibilityElement().accessibilityAddTraits(.isButton)
            .accessibilityLabel(item.title).accessibilityHint("Tap to use. Press and hold to move.")
            .accessibilityAction {use(item,at:placement.position)}
            .accessibilityAction(named:"Move") {beginMove(item)}
            .accessibilityAction(named:"Furniture actions") {selected=item;notice=nil;lastTouch=Date()}
    }
    private func draw(_ item:ReefHomeItem,in c:GraphicsContext,at p:CGPoint,size:Double,time:Double,flipped:Bool=false,interaction:Double?=nil) {
        switch item {
        case .shellSeat:RescueArt.draw(.shellSeat,in:c,at:p,size:size,moving:false,facing:flipped ? -1:1)
        case .pearlLantern:RescueArt.draw(.pearlLantern,in:c,at:p,size:size,moving:false,facing:flipped ? -1:1)
        case .rug:
            var c=c
            let origin=item.homePosition
            c.translateBy(x:p.x,y:p.y);c.scaleBy(x:flipped ? -1:1,y:1)
            c.translateBy(x:-origin.x*1000,y:-origin.y*820);c.scaleBy(x:1,y:0.82)
            RescueArt.draw(.houseRug,in:c,at:.init(x:500,y:500),size:1000,moving:false)
        case .heartChandelier:
            let elapsed=interaction ?? 3
            let angle=elapsed<3 && !reduceMotion ? sin(elapsed * .pi * 3)*8*max(0,1-elapsed/3):0
            HouseRoomArt.drawChandelier(in:c,at:p,flipped:flipped,angle:angle)
        case .coralPlanter:
            var c=c;c.translateBy(x:p.x,y:p.y);c.scaleBy(x:flipped ? -1:1,y:1)
            ReefQuestArt.coral(.rosyFan,in:c,at:.init(x:0,y:0),size:size*0.64,time:time,seed:2,moving:!reduceMotion,light:1)
        }
    }
    @ViewBuilder private func decoration(_ item:ReefHomeItem)->some View {
        switch item {
        case .shellSeat:RescueFriendView(asset:.shellSeat)
        case .pearlLantern:RescueFriendView(asset:.pearlLantern)
        case .coralPlanter:CoralArt(species:.rosyFan,lit:true)
        case .rug,.heartChandelier:HouseDecorationIcon(decoration:item)
        }
    }
    private func fishPosition(_ now:Date)->ReefPoint {
        let t=swimDuration>0 ? min(1,max(0,now.timeIntervalSince(swimBegan)/swimDuration)):1
        let eased=t*t*(3-2*t)
        var p=swimFrom+(swimTo-swimFrom)*eased
        if !reduceMotion {p.y-=sin(t * .pi)*0.025}
        return p
    }
    private func swim(to target:ReefPoint,touch:Bool=true) {
        let now=Date(),from=fishPosition(now)
        swimFrom=from;swimTo=HouseCamera.swimPoint(target);swimBegan=now
        swimDuration=reduceMotion ? 0:max(0.65,min(2.8,(swimTo-from).length*5))
        if abs(swimTo.x-from.x)>0.01 {facing=swimTo.x>from.x ? 1:-1}
        bed.release(.puffpuff);activity=nil;if touch {lastTouch=now}
    }
    private func settlePlayerSwim() {
        let p=fishPosition(Date())
        swimFrom=p;swimTo=p;swimDuration=0;activity=nil;bed.release(.puffpuff)
    }
    private func settleSwim() {
        puffed=false;puffTouch=nil
        settlePlayerSwim()
        baileySwim.settle(at:Date().timeIntervalSinceReferenceDate)
        bed.release(.friend("bailey"))
    }
    private func animationTime(_ now:Date)->Double {reduceMotion ? 0:now.timeIntervalSinceReferenceDate.truncatingRemainder(dividingBy:48)*1000}
    private func focus(_ center:ReefPoint,zoom:Double) {
        lastTouch=Date()
        cameraFrom=visibleCamera(Date());cameraBegan=Date();cameraDuration=reduceMotion ? 0:0.45
        camera = .init(center:center,zoom:zoom)
    }
    private func visibleCamera(_ now:Date)->HouseCamera {
        if reduceMotion {return camera}
        let t=cameraDuration>0 ? min(1,max(0,now.timeIntervalSince(cameraBegan)/cameraDuration)):1
        let e=t*t*(3-2*t)
        return .init(center:cameraFrom.center+(camera.center-cameraFrom.center)*e,zoom:cameraFrom.zoom+(camera.zoom-cameraFrom.zoom)*e)
    }
    private func setZoom(_ zoom:Double) {focus(camera.center,zoom:min(2.4,max(1,zoom)))}
    private func enterOrLeave() {
        guard !entering else{return}
        selected=nil;moving=nil;draft=nil;decorating=false;notice=nil
        if inside {inside=false;approaching=false;settleSwim()}
        else {entering=true;withAnimation(reduceMotion ? nil:.easeInOut(duration:0.8)) {approaching=true}}
    }
    private func exterior(size:CGSize,time:Double)->some View {
        let width=min(size.width,480.0),height=size.height
        return ZStack {
            Canvas {c,_ in CoralHomeArt.draw(in:c,at:.init(x:size.width/2,y:height*0.70),scale:width/350,open:true)}
                .accessibilityHidden(true)
            PipPoseArtwork(inflation:0,joy:1,time:time).frame(width:96,height:81)
                .scaleEffect(approaching ? 0.32:1)
                .position(x:approaching ? size.width/2:size.width/2-width*0.28,y:height*(approaching ? 0.70:0.82))
                .accessibilityLabel("PuffPuff outside his coral house")
        }
    }
}

private struct HouseCamera {
    var center=ReefPoint(x:0.5,y:0.5)
    var zoom=1.0
    static func world(_ p:ReefPoint)->CGPoint {.init(x:p.x*1000,y:p.y*820)}
    static func swimPoint(_ p:ReefPoint)->ReefPoint {.init(x:min(0.90,max(0.10,p.x)),y:min(0.87,max(0.35,p.y)))}
    struct Frame {
        let scale:Double
        let offset:CGPoint
        func screen(_ p:ReefPoint)->CGPoint {.init(x:p.x*1000*scale+offset.x,y:p.y*820*scale+offset.y)}
        func normalized(_ p:CGPoint)->ReefPoint {.init(x:(p.x-offset.x)/(1000*scale),y:(p.y-offset.y)/(820*scale))}
    }
    func clamped(_ size:CGSize)->Self {
        let s=max(0.01,min(size.width/1000,size.height/820)*zoom)
        let hx=min(0.5,size.width/(2000*s)),hy=min(0.5,size.height/(1640*s))
        return .init(center:.init(x:min(1-hx,max(hx,center.x)),y:min(1-hy,max(hy,center.y))),zoom:zoom)
    }
    func frame(_ size:CGSize)->Frame {
        let bounded=clamped(size),s=max(0.01,min(size.width/1000,size.height/820)*zoom)
        return .init(scale:s,offset:.init(x:size.width/2-bounded.center.x*1000*s,y:size.height/2-bounded.center.y*820*s))
    }
}

private enum HouseRoomArt {
    static func draw(in c:GraphicsContext,time:Double) {
        var room=c;room.scaleBy(x:1,y:0.82)
        // Fixed windows are part of the architecture; decor uses separate Affinity paths.
        RescueArt.draw(.interior,in:room,at:.init(x:500,y:500),size:1000,moving:false)
        // A later world will reveal the room concealed behind this collapse.
        RescueArt.draw(.hiddenRoomWall,in:room,at:.init(x:500,y:500),size:1000,moving:false)
    }
    static func drawChandelier(in c:GraphicsContext,at p:CGPoint,flipped:Bool,angle:Double) {
        let scale=1000.0/300,verticalScale=820.0/300
        let anchor=CGPoint(x:p.x,y:ReefHomeGeometry.ceilingY(at:p.x/1000)*820+3*verticalScale)
        let eyelet=CGPoint(x:p.x,y:p.y+7*verticalScale)
        // Suspension length follows the ceiling at the fixture's current position.
        // The cord and heart swing from that fixed ceiling point together.
        var hanging=c
        hanging.translateBy(x:anchor.x,y:anchor.y);hanging.rotate(by:.degrees(angle))
        hanging.translateBy(x:-anchor.x,y:-anchor.y)
        var cord=Path();cord.move(to:anchor);cord.addLine(to:eyelet)
        hanging.stroke(cord,with:.color(Color(red:126/255.0,green:165/255.0,blue:140/255.0)),style:.init(lineWidth:1.6*scale,lineCap:.round))
        let origin=ReefHomeItem.heartChandelier.homePosition
        hanging.translateBy(x:p.x,y:p.y);hanging.scaleBy(x:flipped ? -1:1,y:1)
        hanging.translateBy(x:-origin.x*1000,y:-origin.y*820);hanging.scaleBy(x:1,y:0.82)
        RescueArt.draw(.heartChandelier,in:hanging,at:.init(x:500,y:500),size:1000,moving:false,
                       excluding:["ceiling-canopy","hanging-shell"])
        let canopy=Path(ellipseIn:.init(x:anchor.x-5*scale,y:anchor.y-2.5*verticalScale,width:10*scale,height:4.2*verticalScale))
        c.fill(canopy,with:.color(Color(red:238/255.0,green:220/255.0,blue:178/255.0)))
        c.stroke(canopy,with:.color(Color(red:101/255.0,green:150/255.0,blue:139/255.0)),lineWidth:0.8*scale)
    }
    static func lampGlow(in c:GraphicsContext,at p:CGPoint,flipped:Bool) {
        let center=CGPoint(x:p.x+(flipped ? -25:25),y:p.y-20)
        c.fill(Path(ellipseIn:.init(x:center.x-150,y:center.y-160,width:300,height:320)),with:.radialGradient(Gradient(colors:[ReefTheme.gold.opacity(0.35),.clear]),center:center,startRadius:4,endRadius:160))
    }
}

private struct HouseDecorationIcon:View {
    let decoration:ReefHomeItem
    var body:some View {
        Canvas {c,size in
            let bounds=decoration == .rug ? CGRect(x:88,y:203,width:124,height:52):CGRect(x:130,y:95,width:36,height:34)
            let scale=min(size.width/bounds.width,size.height/bounds.height)
            var icon=c
            icon.clip(to:Path(CGRect(origin:.zero,size:size)))
            icon.translateBy(x:size.width/2-bounds.midX*scale,y:size.height/2-bounds.midY*scale)
            icon.scaleBy(x:scale,y:scale)
            RescueArt.draw(decoration == .rug ? .houseRug:.heartChandelier,in:icon,
                           at:.init(x:150,y:150),size:300,moving:false)
        }.accessibilityHidden(true)
    }
}

private struct HouseControlIcon:View {
    let asset:RescueArt.Asset
    var size:Double=42
    init(_ asset:RescueArt.Asset,size:Double=42) {self.asset=asset;self.size=size}
    var body:some View {
        Canvas {c,s in RescueArt.draw(asset,in:c,at:.init(x:s.width/2,y:s.height/2),size:s.width,moving:false)}
            .frame(width:size,height:size).accessibilityHidden(true)
    }
}
