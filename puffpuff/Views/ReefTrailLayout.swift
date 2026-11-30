import Foundation

/// Presentation geometry only. Never changes the authored reef or its saved coordinates.
enum ReefTrailLayout {
    /// Convert the live safe container into the full artwork's coordinates.
    static func contentBounds(safeFrame:CGRect,canvasFrame:CGRect,bottomInset:CGFloat)->CGRect {
        let safe=CGRect(x:safeFrame.minX,y:safeFrame.minY,width:safeFrame.width,
                        height:max(1,safeFrame.height-bottomInset)).intersection(canvasFrame)
        return safe.offsetBy(dx:-canvasFrame.minX,dy:-canvasFrame.minY)
    }

    static func fishPoint(_ desired:CGPoint,width:CGFloat,bounds:CGRect)->CGPoint {
        // Covers the asymmetric Affinity anchor, breathing, fins and inflation.
        position(desired,item:.init(width:width*1.2,height:width*1.05),
                 bounds:bounds.insetBy(dx:8,dy:8),avoiding:[])
    }

    static func mapFrame(preferred:CGPoint,bounds:CGRect,avoiding regions:[CGRect])->CGRect {
        let candidates=freeRects(in:bounds,avoiding:regions).map { space in
            // Leave a small gap, including for fractional folded-pane geometry.
            let rect=space.insetBy(dx:0.5,dy:0.5)
            let scale=min(1,rect.width/96,rect.height/120)
            let size=CGSize(width:96*scale,height:120*scale)
            let p=position(preferred,item:size,bounds:rect,avoiding:[])
            return CGRect(x:p.x-size.width/2,y:p.y-size.height/2,width:size.width,height:size.height)
        }
        // Respect the chosen corner while allowing a modestly smaller map.
        // Keep a 48-point minimum touch width; otherwise choose the largest fit.
        let comfortable=candidates.filter { $0.width>=48 }
        let choices=comfortable.isEmpty ? candidates:comfortable
        return choices.min { a,b in
            if comfortable.isEmpty && abs(a.width-b.width)>0.01 {return a.width>b.width}
            let da=hypot(a.midX-preferred.x,a.midY-preferred.y),db=hypot(b.midX-preferred.x,b.midY-preferred.y)
            if abs(da-db)>0.001 {return da<db}
            if abs(a.width-b.width)>0.01 {return a.width>b.width}
            return a.midY != b.midY ? a.midY>b.midY:a.midX>b.midX
        } ?? .zero
    }

    static func position(_ desired: CGPoint, item: CGSize, bounds: CGRect,
                         avoiding regions: [CGRect]) -> CGPoint {
        let regions = regions.filter { !$0.isEmpty && !$0.isNull && $0.intersects(bounds) }
        let halfW = min(item.width, bounds.width) / 2
        let halfH = min(item.height, bounds.height) / 2
        func clamp(_ p: CGPoint) -> CGPoint {
            .init(x: min(bounds.maxX - halfW, max(bounds.minX + halfW, p.x)),
                  y: min(bounds.maxY - halfH, max(bounds.minY + halfH, p.y)))
        }
        let origin = clamp(desired)
        guard !regions.isEmpty else { return origin }
        var xs = [origin.x, bounds.minX + halfW, bounds.maxX - halfW]
        var ys = [origin.y, bounds.minY + halfH, bounds.maxY - halfH]
        for region in regions {
            xs += [region.minX - halfW - 1, region.maxX + halfW + 1]
            ys += [region.minY - halfH - 1, region.maxY + halfH + 1]
        }
        let candidates = xs.flatMap { x in ys.map { clamp(.init(x: x, y: $0)) } }
            .filter { p in
                let frame = CGRect(x: p.x - halfW, y: p.y - halfH, width: halfW * 2, height: halfH * 2)
                return regions.allSatisfy { !$0.intersects(frame) }
            }
        return candidates.min { a, b in
            let da = hypot(a.x - desired.x, a.y - desired.y)
            let db = hypot(b.x - desired.x, b.y - desired.y)
            if abs(da - db) > 0.001 { return da < db }
            // On equal book-side choices, prefer the trailing region. For a
            // horizontal fold, keep a popup above the fold if either side fits.
            return a.x != b.x ? a.x > b.x : a.y < b.y
        } ?? origin
    }

    static func freeRects(in bounds: CGRect, avoiding regions: [CGRect]) -> [CGRect] {
        regions.reduce([bounds]) { rects, region in
            rects.flatMap { rect -> [CGRect] in
                let cut = rect.intersection(region)
                guard !cut.isEmpty && !cut.isNull else { return [rect] }
                return [CGRect(x: rect.minX, y: rect.minY, width: cut.minX-rect.minX, height: rect.height),
                        CGRect(x: cut.maxX, y: rect.minY, width: rect.maxX-cut.maxX, height: rect.height),
                        CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: cut.minY-rect.minY),
                        CGRect(x: rect.minX, y: cut.maxY, width: rect.width, height: rect.maxY-cut.maxY)]
                    .filter { $0.width > 1 && $0.height > 1 }
            }
        }
    }

    static func popupFrame(preferred: CGPoint, size: CGSize, bounds: CGRect, avoiding regions: [CGRect]) -> CGRect {
        let candidates = freeRects(in: bounds, avoiding: regions).map { rect in
            let size = CGSize(width: min(size.width,rect.width),height: min(size.height,rect.height))
            let p = position(preferred,item:size,bounds:rect,avoiding:[])
            return CGRect(x:p.x-size.width/2,y:p.y-size.height/2,width:size.width,height:size.height)
        }
        return candidates.min { a,b in
            let areaA=a.width*a.height,areaB=b.width*b.height
            if abs(areaA-areaB)>0.01 {return areaA>areaB}
            let da=hypot(a.midX-preferred.x,a.midY-preferred.y),db=hypot(b.midX-preferred.x,b.midY-preferred.y)
            if abs(da-db)>0.001 {return da<db}
            return a.midX != b.midX ? a.midX>b.midX:a.midY<b.midY
        } ?? bounds
    }

    static func division(in bounds:CGRect, regions:[CGRect])->CGRect? {
        regions.first { region in
            let cut=region.intersection(bounds)
            return !cut.isEmpty && !cut.isNull &&
                (cut.height>=bounds.height*0.9 && cut.minX>bounds.minX && cut.maxX<bounds.maxX ||
                 cut.width>=bounds.width*0.9 && cut.minY>bounds.minY && cut.maxY<bounds.maxY)
        }
    }

    private static func panes(in bounds:CGRect,fold:CGRect)->[CGRect] {
        fold.height>fold.width
            ? [CGRect(x:bounds.minX,y:bounds.minY,width:fold.minX-bounds.minX,height:bounds.height),
               CGRect(x:fold.maxX,y:bounds.minY,width:bounds.maxX-fold.maxX,height:bounds.height)]
            : [CGRect(x:bounds.minX,y:bounds.minY,width:bounds.width,height:fold.minY-bounds.minY),
               CGRect(x:bounds.minX,y:fold.maxY,width:bounds.width,height:bounds.maxY-fold.maxY)]
    }
    private static func groups(_ desired:[CGPoint],fold:CGRect)->[[Int]] {
        let vertical=fold.height>fold.width
        return (0...1).map { side in
            desired.indices.filter {
                (vertical ? desired[$0].x<fold.midX:desired[$0].y<fold.midY) == (side==0)
            }.sorted {vertical ? desired[$0].y<desired[$1].y:desired[$0].x<desired[$1].x}
        }
    }
    private static func discoveryPanes(_ desired:[CGPoint],bounds:CGRect,fold:CGRect,regions:[CGRect])->[CGRect] {
        let panes=panes(in:bounds,fold:fold),groups=groups(desired,fold:fold)
        let avoid=regions+[CGRect(x:bounds.minX-4,y:bounds.minY-4,width:96,height:120)]
        return (0...1).map { side in
            let count=max(1,groups[side].count)
            func capacity(_ rect:CGRect)->CGFloat {
                let columns=gridColumns(count:count,size:rect.size),rows=ceil(CGFloat(count)/CGFloat(columns))
                return min(rect.width/CGFloat(columns)-24,rect.height/rows-42)
            }
            return freeRects(in:panes[side],avoiding:avoid).max { a,b in
                let ca=capacity(a),cb=capacity(b)
                if abs(ca-cb)>0.001 {return ca<cb}
                return a.width*a.height<b.width*b.height
            } ?? panes[side]
        }
    }
    static func discoverySize(_ preferred:CGFloat,desired:[CGPoint],bounds:CGRect,regions:[CGRect])->CGFloat {
        guard let fold=division(in:bounds,regions:regions) else{return preferred}
        let panes=discoveryPanes(desired,bounds:bounds,fold:fold,regions:regions),groups=groups(desired,fold:fold)
        var room=preferred
        for side in 0...1 where !groups[side].isEmpty {
            let size=panes[side].size,count=groups[side].count
            let columns=gridColumns(count:count,size:size),rows=ceil(CGFloat(count)/CGFloat(columns))
            room=min(room,size.width/CGFloat(columns)-24,size.height/rows-42)
        }
        return max(1,room)
    }

    private static func gridColumns(count:Int,size:CGSize)->Int {
        (1...max(1,count)).max { a,b in
            func room(_ columns:Int)->CGFloat {
                min(size.width/CGFloat(columns)-24,size.height/ceil(CGFloat(count)/CGFloat(columns))-42)
            }
            return room(a)<room(b)
        } ?? 1
    }

    /// Keep each discovery's drawing and tap target together. A folded reef uses
    /// two rows or columns, leaving room for the fifth discovery instead of
    /// displacing it on top of its neighbor.
    static func discoveries(_ desired:[CGPoint],item:CGSize,bounds:CGRect,regions:[CGRect])->[CGPoint] {
        // Camera regions above the reef must not trigger folded-pane packing.
        let regions=regions.filter { !$0.isEmpty && !$0.isNull && $0.intersects(bounds) }
        guard !regions.isEmpty else{return desired}
        var result=desired
        if let fold=division(in:bounds,regions:regions) {
            let panes=discoveryPanes(desired,bounds:bounds,fold:fold,regions:regions),groups=groups(desired,fold:fold)
            for side in 0...1 {
                let indices=groups[side]
                let pane=panes[side]
                let columns=gridColumns(count:indices.count,size:pane.size)
                let rows=max(1,Int(ceil(Double(indices.count)/Double(columns))))
                for (index,id) in indices.enumerated() {
                    result[id] = .init(x:pane.minX+pane.width*(CGFloat(index%columns)+0.5)/CGFloat(columns),
                                       y:pane.minY+pane.height*(CGFloat(index/columns)+0.5)/CGFloat(rows))
                }
            }
        }
        var avoid=regions+[CGRect(x:bounds.minX-4,y:bounds.minY-4,width:96,height:120)]
        for id in result.indices {
            let p=position(result[id],item:item,bounds:bounds,avoiding:avoid)
            result[id]=p
            avoid.append(CGRect(x:p.x-item.width/2-1,y:p.y-item.height/2-1,width:item.width+2,height:item.height+2))
        }
        return result
    }
}

#if canImport(SwiftUI)
import SwiftUI

extension ReefTrailLayout {
    static func reservedAreas(in proxy: GeometryProxy) -> [CGRect] {
        #if os(iOS)
        if #available(iOS 27.1, *) {
            return (proxy.reservedRegions(kind: .division) + proxy.reservedRegions(kind: .occlusion)).map { region in
                let m = region.margins
                return CGRect(x: region.frame.minX - m.leading, y: region.frame.minY - m.top,
                              width: region.frame.width + m.leading + m.trailing,
                              height: region.frame.height + m.top + m.bottom)
            }
        }
        #endif
        return []
    }
}

/// Measures the real popup, including wrapped text. Short windows can scroll it.
struct ReefTrailFloating<Content: View>: View {
    let preferred: CGPoint
    let bounds: CGRect
    let regions: [CGRect]
    var maxWidth: CGFloat = 280
    @ViewBuilder var content: () -> Content
    @State private var measuredHeight: CGFloat = 180

    var body: some View {
        let frame = ReefTrailLayout.popupFrame(preferred:preferred,size:.init(width:maxWidth,height:measuredHeight),
                                               bounds:bounds,avoiding:regions)
        ScrollView(.vertical) {
            content().frame(width: frame.width).fixedSize(horizontal: false, vertical: true)
                .onGeometryChange(for: CGFloat.self) { $0.size.height } action: { measuredHeight = $0 }
        }
        .scrollIndicators(.hidden)
        .scrollDisabled(measuredHeight <= frame.height)
        .frame(width: frame.width, height: frame.height)
        .position(x:frame.midX,y:frame.midY)
    }
}
#endif
