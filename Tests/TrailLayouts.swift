import Foundation

private func require(_ condition:@autoclosure ()->Bool,_ message:@autoclosure ()->String="Trail layout check failed") {
    if !condition() { fatalError(message()) }
}

@main struct CheckTrailLayouts {
    @MainActor static func main() throws {
        // Viewport sizes, not assumed device identities: compact, short/wide,
        // tablet portrait/landscape, and narrow multitasking windows.
        let sizes:[(Double,Double)] = [(320,420),(393,620),(520,720),(680,340),(740,260),(852,240),
            (744,460),(820,980),(1000,680),(1194,730),(1366,820),(420,720)]
        var state=FirstReefProgress()
        state.completed=true
        state.cleared=Set(FirstReef.clearances.map(\.id))
        state.coveSearches=ReefCove.allIDs
        state.visited=Set(FirstReef.destinations.map(\.id))
        var checked=0
        for node in FirstReef.destinations {
            let exits=FirstReef.neighbors(node.id,state:state).map(FirstReef.node)
            for (w,h) in sizes {
                let positions=ReefCove.exitLayout(from:node.id,exits:exits,width:w,height:h)
                require(positions.count==exits.count)
                for (id,p) in positions {
                    require(p.x>=46 && p.x<=w-46 && p.y>=39 && p.y<=h-39,"Offscreen exit: \(node.id), \(id), \(w)×\(h)")
                    require(p.x-46>=104 || p.y-39>=132,"Exit overlaps initial map: \(node.id)")
                    for (other,q) in positions where id != other {
                        require(abs(p.x-q.x)>=92 || abs(p.y-q.y)>=78,"Exit collision: \(node.id), \(id), \(other), \(w)×\(h)")
                    }
                    if ReefCove.school(in:node.id) != nil {
                        let school=ReefCove.schoolPoint(width:w,height:h)
                        require(abs(p.x-school.x)>=min(52,w*0.125)+66 || abs(p.y-school.y)>=82,"School/exit collision")
                    }
                    let destination=FirstReef.node(id)
                    let canvas=ReefPoint(x:w,y:h),origin=ReefPoint(x:0.24,y:0.69)
                    let first=ReefCove.travelFrame(from:node.point,to:destination.point,start:origin,size:canvas,fraction:0)
                    let last=ReefCove.travelFrame(from:node.point,to:destination.point,start:origin,size:canvas,fraction:1)
                    require((first.fish-ReefPoint(x:origin.x*w,y:origin.y*h)).length<0.0001)
                    require((last.fish-ReefPoint(x:w*0.5,y:h*0.51)).length<0.0001)
                    require(last.newOffset.length<0.0001)
                }
                for right in [false,true] { for lower in [false,true] {
                    let corner=ReefCove.mapCorner(.init(x:right ? w:0,y:lower ? h:0),size:.init(x:w,y:h),bottomInset:34)
                    require(corner.x==(right ? w-112:0) && corner.y==(lower ? h-170:0))
                } }
                checked += 1
            }
        }
        print("\(checked) cove/viewports: exits, map corners, school spacing and travel endpoints passed")

        // Active folds and a camera intrusion must leave every control whole,
        // including centered discoveries, school signs and measured popup heights.
        let bounds=CGRect(x:24,y:12,width:752,height:576)
        let regionSets:[ [CGRect] ] = [
            [.init(x:380,y:0,width:40,height:600)],
            [.init(x:0,y:280,width:800,height:40)],
            [.init(x:380,y:0,width:40,height:600),.init(x:700,y:0,width:100,height:90)],
            [.init(x:0,y:0,width:70,height:140)]
        ]
        var reservedChecks=0
        for regions in regionSets {
            for size in [CGSize(width:160,height:180),.init(width:104,height:76),.init(width:280,height:210),.init(width:96,height:120)] {
                for x in [0.24,0.5,0.76] {for y in [0.18,0.42,0.69,0.9] {
                    let p=ReefTrailLayout.position(.init(x:x*800,y:y*600),item:size,bounds:bounds,avoiding:regions)
                    let frame=CGRect(x:p.x-size.width/2,y:p.y-size.height/2,width:size.width,height:size.height)
                    require(bounds.contains(frame),"Control escapes its usable bounds")
                    require(regions.allSatisfy{!$0.intersects(frame)},"Control crosses an active reserved region")
                    reservedChecks += 1
                }}
            }
        }
        let narrow=CGRect(x:12,y:12,width:576,height:500)
        let fold=CGRect(x:280,y:0,width:40,height:550)
        let narrowPopup=ReefTrailLayout.popupFrame(preferred:.init(x:300,y:250),size:.init(width:380,height:200),bounds:narrow,avoiding:[fold])
        require(narrowPopup.width<280 && narrowPopup.width>240,"Popup must fit one side of a narrow book fold")
        require(narrowPopup.midX>fold.maxX,"Centered popup should prefer the trailing side on an equal choice")
        print("\(reservedChecks) reserved-region placements plus narrow popup sizing passed")

        let horizontal=CGRect(x:0,y:280,width:800,height:40)
        let tall=ReefTrailLayout.popupFrame(preferred:.init(x:400,y:300),size:.init(width:380,height:450),
                                            bounds:bounds,avoiding:[horizontal])
        require(tall.height<450 && !tall.intersects(horizontal) && bounds.contains(tall),"Tall popup must scroll inside one pane")
        var groups=0
        for (w,h) in [(800.0,600.0),(720,700),(1024,700),(744,460),(900,300)] {
            let usable=CGRect(x:12,y:12,width:w-24,height:h-58)
            for fold in [CGRect(x:w/2-20,y:0,width:40,height:h),CGRect(x:0,y:h/2-20,width:w,height:40),
                         CGRect(x:w*0.2,y:0,width:36,height:h),CGRect(x:0,y:h*0.25,width:w,height:36)] {
                for node in FirstReef.destinations {
                    let objects=ReefCove.objects(in:node.id)
                    let desired=objects.map {object -> CGPoint in
                        let p=ReefCove.objectPoint(object.slot,in:node.id,width:w,height:h)
                        return .init(x:p.x,y:p.y)
                    }
                    let art=ReefTrailLayout.discoverySize(160,desired:desired,bounds:usable,regions:[fold])
                    let item=CGSize(width:art+20,height:art+40)
                    let positions=ReefTrailLayout.discoveries(desired,item:item,bounds:usable,regions:[fold])
                    var frames:[CGRect]=[]
                    for p in positions {
                        let frame=CGRect(x:p.x-item.width/2,y:p.y-item.height/2,width:item.width,height:item.height)
                        require(usable.contains(frame) && !fold.intersects(frame),"Discovery leaves a clear pane: \(node.id), \(w)×\(h)")
                        require(frames.allSatisfy{!$0.intersects(frame)},"Discoveries overlap after folding: \(node.id), \(w)×\(h)")
                        frames.append(frame)
                    }
                    groups += 1
                }
            }
        }
        print("\(groups) folded discovery groups remain separate; tall popup scroll viewport passed")

        // Regressions from Duo screenshots: asymmetric side bars, a clipped
        // swimming fish, and a moved map hiding the lower-right kelp price.
        let canvas=CGRect(x:20,y:40,width:500,height:640)
        for safe in [CGRect(x:20,y:40,width:410,height:640),CGRect(x:110,y:40,width:410,height:640)] {
            let content=ReefTrailLayout.contentBounds(safeFrame:safe,canvasFrame:canvas,bottomInset:34)
            require(content.minX==safe.minX-canvas.minX && content.width==410 && content.height==606,
                    "Safe area must translate once without narrowing the artwork")
            for fishWidth in [88.0,106,128] { for x in [-20.0,0,250,500,540] { for y in [0.0,320,640] {
                let point=ReefTrailLayout.fishPoint(.init(x:x,y:y),width:fishWidth,bounds:content)
                let sprite=CGRect(x:point.x-fishWidth*0.6,y:point.y-fishWidth*0.525,
                                  width:fishWidth*1.2,height:fishWidth*1.05)
                require(content.contains(sprite),"Whole fish must fit after a side-bar or size change")
            } } }
        }
        let compactBounds=CGRect(x:12,y:12,width:372,height:516)
        let compactPoints=(0..<5).map { slot -> CGPoint in
            let p=ReefCove.objectPoint(slot,in:"start",width:396,height:540)
            return .init(x:p.x,y:p.y)
        }
        let outsideCamera=CGRect(x:340,y:-140,width:56,height:80)
        require(ReefTrailLayout.discoveries(compactPoints,item:.init(width:148,height:168),
            bounds:compactBounds,regions:[outsideCamera]) == compactPoints,
            "An off-canvas camera must not repack the closed-screen reef")
        let cornerBounds=CGRect(x:0,y:0,width:400,height:500)
        let cornerBlock=CGRect(x:200,y:260,width:200,height:140)
        let lowerMap=ReefTrailLayout.mapFrame(preferred:.init(x:352,y:440),bounds:cornerBounds,avoiding:[cornerBlock])
        require(lowerMap.midX>300 && lowerMap.minY>=400 && lowerMap.width>=67.2,
                "A usable lower-corner fit must win over a larger map on the opposite side")
        var mapChecks=0
        for (w,h) in [(320.0,420.0),(396,540),(700,600)] {
            let content=CGRect(x:60,y:0,width:w,height:h),usable=content.insetBy(dx:12,dy:12)
            for regions in [[],[CGRect(x:60+w/2-18,y:0,width:36,height:h)]] {
                for node in FirstReef.destinations {
                    let objects=ReefCove.objects(in:node.id)
                    let desired=objects.map { object -> CGPoint in
                        let p=ReefCove.objectPoint(object.slot,in:node.id,width:w,height:h)
                        return .init(x:60+p.x,y:p.y)
                    }
                    let art=ReefTrailLayout.discoverySize(min(128,w*0.36,h*0.27),desired:desired,bounds:usable,regions:regions)
                    let points=ReefTrailLayout.discoveries(desired,item:.init(width:art+20,height:art+40),bounds:usable,regions:regions)
                    let occupied=points.map {CGRect(x:$0.x-art/2-10,y:$0.y-art/2-10,width:art+20,height:art+40)}
                    for x in [content.minX,content.maxX] {for y in [content.minY,content.maxY] {
                        let map=ReefTrailLayout.mapFrame(preferred:.init(x:x,y:y),bounds:usable,avoiding:regions+occupied)
                        require(map.width>0 && usable.contains(map),"Map must remain on screen")
                        require(abs(map.width/map.height-0.8)<0.0001,"Map must preserve its aspect ratio")
                        require((regions+occupied).allSatisfy{!$0.intersects(map)},"Map covers a discovery or fold: \(node.id)")
                        mapChecks += 1
                    } }
                }
            }
        }
        print("Asymmetric safe areas and whole-sprite bounds passed; \(mapChecks) moved-map placements clear discoveries")

        // A separate, artificial review save. Never load or modify a player's save.
        let directory=URL(fileURLWithPath:CommandLine.arguments[1]).appendingPathComponent("review")
        let defaults=UserDefaults(suiteName:"trail-layout-review-\(UUID())")!
        var fresh=ReefProgress();fresh.glow=500;fresh.hasSeenTrailIntro=true
        try ReefSaveFile(defaults:defaults,directory:directory).write(fresh)
        let store=ReefStore(defaults:defaults,saveDirectory:directory)
        require(store.uncoverCove(ReefCove.objects(in:"start")[0].id) != nil)
        print("Review fixture: \(directory.path)")
    }
}
