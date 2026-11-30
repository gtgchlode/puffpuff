import Foundation

/// A reservation covers the approach as well as lying down, so two fish cannot
/// arrive at the same bed. Occupancy is presentation state, never a game reward.
struct ReefHomeBed {
    enum Occupant:Equatable {case puffpuff,friend(String)}
    private(set) var occupant:Occupant?
    mutating func claim(_ fish:Occupant)->Bool {
        guard occupant == nil || occupant == fish else{return false}
        occupant=fish;return true
    }
    mutating func release(_ fish:Occupant) {if occupant == fish {occupant=nil}}
}

/// Presentation-only wandering in normalized house coordinates. No player,
/// camera or input state drives a guest's route. A bed reservation only controls availability.
struct ReefGuestSwim {
    struct Pose {
        let position: CGPoint
        let facing: Double
        let heading: Double
        let effort: Double
    }

    private var from: CGPoint
    private var destination: CGPoint
    private var began = 0.0
    private var duration = 0.0
    private var facing = 1.0
    private var nextMoveAt: Double?
    private var randomState: UInt64
    private var lastStop = -1
    private(set) var visitingBed = false
    var bedArrival:Double {began+duration}
    func isLyingDown(at time:Double)->Bool {visitingBed && time >= bedArrival}

    init(seed: UInt64, position: CGPoint = CGPoint(x: 0.64, y: 0.69)) {
        randomState = seed
        from = position
        destination = position
    }

    mutating func resume(at time: Double) {
        settle(at: time)
        nextMoveAt = time + random(in: 0.9...2.1)
    }

    /// Called by this guest's own cancellable task; returns its next wake-up.
    mutating func advance(at time:Double)->Double {
        var unusedBed=ReefHomeBed()
        return advance(at:time,bedPoint:nil,bed:&unusedBed)
    }

    mutating func advance(at time:Double,bedPoint:CGPoint?,bed:inout ReefHomeBed)->Double {
        guard let nextMoveAt else { return 1 }
        guard time >= nextMoveAt else { return nextMoveAt - time }
        bed.release(.friend("bailey"))
        let wasVisitingBed=visitingBed
        visitingBed=false
        let current = pose(at: time).position
        if !wasVisitingBed,let bedPoint,random(in:0...1)<0.4,bed.claim(.friend("bailey")) {
            visitingBed=true
            travel(to:bedPoint,from:current,at:time)
            self.nextMoveAt=time+duration+random(in:10...18)
            return self.nextMoveAt!-time
        }
        // Scattered resting places, not a loop around the room or PuffPuff.
        let stops = [CGPoint(x: 0.25, y: 0.47), CGPoint(x: 0.30, y: 0.68),
                     CGPoint(x: 0.53, y: 0.55), CGPoint(x: 0.70, y: 0.74),
                     CGPoint(x: 0.77, y: 0.49), CGPoint(x: 0.24, y: 0.77)]
        let candidates = stops.indices.filter {
            $0 != lastStop && hypot(stops[$0].x - current.x, stops[$0].y - current.y) > 0.20
        }
        let index = candidates[min(candidates.count - 1, Int(random(in: 0...1) * Double(candidates.count)))]
        lastStop = index
        let target=CGPoint(x:stops[index].x+random(in:-0.035...0.035),
                           y:stops[index].y+random(in:-0.02...0.02))
        travel(to:target,from:current,at:time)
        self.nextMoveAt = time + duration + random(in: 1.1...3.2)
        return self.nextMoveAt! - time
    }

    private mutating func travel(to target:CGPoint,from current:CGPoint,at time:Double) {
        from=current;destination=target
        let dx=target.x-current.x,dy=target.y-current.y
        if abs(dx)>0.025 {facing=dx>0 ? 1:-1}
        began=time
        duration=min(5.6,max(2.3,hypot(dx,dy)*random(in:7.5...9.5)))
    }

    mutating func cancelBedVisit(at time:Double) {
        guard visitingBed else{return}
        resume(at:time)
    }

    func pose(at time: Double) -> Pose {
        let t = duration > 0 ? min(1, max(0, (time - began) / duration)) : 1
        let eased = t * t * (3 - 2 * t)
        let dx = destination.x - from.x, dy = destination.y - from.y
        let effort = t > 0 && t < 1 ? pow(sin(t * .pi), 2) : 0
        let arc = pow(sin(eased * .pi), 2) * min(0.018, hypot(dx, dy) * 0.06)
        let point = CGPoint(x: from.x + dx * eased, y: from.y + dy * eased - arc)
        return Pose(position: point, facing: facing,
                    heading: min(1, max(-1, dx * 5)) * effort, effort: effort)
    }

    mutating func settle(at time: Double) {
        let current = pose(at: time)
        from = current.position
        destination = current.position
        duration = 0
        nextMoveAt = nil
        visitingBed = false
        // Keep the last facing direction while resting or under Reduce Motion.
        facing = current.facing
    }

    private mutating func random(in range: ClosedRange<Double>) -> Double {
        randomState = randomState &* 6364136223846793005 &+ 1442695040888963407
        let fraction = Double(randomState >> 11) / 9007199254740992
        return range.lowerBound + (range.upperBound - range.lowerBound) * fraction
    }
}
