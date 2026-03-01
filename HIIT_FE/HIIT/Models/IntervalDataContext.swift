import Foundation

struct IntervalDataContext {
    let lapTime: TimeInterval
    let lapDistance: Double
    let sprintDistance: Int
    let totalSets: Int
    let currentSet: Int
    let currentPhase: IntervalPhase
    let pace: Double
    let avgPace: Double
    let totalDistance: Double
    let paceDiffSeconds: Int
    let heartRate: Double
    let duration: TimeInterval
    let calories: Double
}
