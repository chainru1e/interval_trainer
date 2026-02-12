import Foundation

// MARK: - Workout Response DTO
struct WorkoutResponseDTO: Decodable {
    let id: Int
    let type: String
    let device: String
    let startTime: String
    let endTime: String
    let distance: Double?
    let duration: Int?
    let avgPace: Double?
    let avgHeartRate: Int?
    let calories: Double?
    let totalSets: Int?
    let sprintDistance: Int?
    let sprintPaceSeconds: Int?
    let recoveryPaceSeconds: Int?
    let laps: [LapResponseDTO]?
    let createdAt: String
}

// MARK: - Lap Response DTO
struct LapResponseDTO: Decodable {
    let id: Int
    let number: Int
    let distance: Double
    let duration: Int
    let avgPace: Double
    let avgHeartRate: Int
    let type: String?
}
