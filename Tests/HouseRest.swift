import Foundation
import CoreGraphics

@main struct HouseRestCheck {
    static func main() {
        func near(_ a:CGPoint,_ b:CGPoint)->Bool {hypot(a.x-b.x,a.y-b.y)<1e-9}
        var bed=ReefHomeBed()
        precondition(bed.claim(.puffpuff))
        precondition(!bed.claim(.friend("bailey")))
        bed.release(.friend("bailey"))
        precondition(bed.occupant == .puffpuff)
        bed.release(.puffpuff)
        precondition(bed.claim(.friend("bailey")))
        precondition(!bed.claim(.puffpuff))
        bed.release(.friend("bailey"))
        let cushion=CGPoint(x:0.23,y:0.715)
        var guest=ReefGuestSwim(seed:0xBA11E)
        guest.resume(at:0)
        var time=0.0,visits=0
        for _ in 0..<80 {
            let before=guest.pose(at:time)
            let delay=guest.advance(at:time,bedPoint:cushion,bed:&bed)
            precondition(near(guest.pose(at:time).position,before.position),"Choosing a destination cannot teleport the guest")
            if guest.visitingBed {
                visits+=1
                precondition(bed.occupant == .friend("bailey") && !bed.claim(.puffpuff))
                precondition(!guest.isLyingDown(at:time))
                let arrival=guest.bedArrival
                precondition(guest.isLyingDown(at:arrival) && near(guest.pose(at:arrival).position,cushion))
                precondition(near(guest.pose(at:arrival+1).position,cushion),"Rest must stay on the cushion")
            }
            time+=delay+0.001
        }
        precondition(visits>2,"Guests must use the bed on their own schedule")
        bed.release(.friend("bailey"));guest.cancelBedVisit(at:time)
        precondition(bed.claim(.puffpuff))
        for _ in 0..<50 {
            time+=guest.advance(at:time,bedPoint:cushion,bed:&bed)+0.001
            precondition(!guest.visitingBed && bed.occupant == .puffpuff)
        }
        bed.release(.puffpuff)
        while !guest.visitingBed {time+=guest.advance(at:time,bedPoint:cushion,bed:&bed)+0.001}
        let current=guest.pose(at:time).position
        guest.cancelBedVisit(at:time);bed.release(.friend("bailey"))
        precondition(!guest.visitingBed && near(guest.pose(at:time).position,current) && bed.occupant==nil)
        guest.settle(at:time)
        precondition(near(guest.pose(at:time+100).position,current))
        print("Bed occupancy: exclusive reservation, continuous approach, lying on cushion, independent guest visits, occupied-bed refusal, move/store release and pause passed")
    }
}
