import Foundation

// MARK: - Workout Request DTO
struct WorkoutRequestDTO: Encodable {
    let type: String            // BASIC, TREADMILL, TRACK, INTERVAL_TRACK
    let device: String          // IPHONE
    let startTime: String       // ISO8601
    let endTime: String         // ISO8601
    let distance: Double?       // 미터
    let duration: Int?          // 초
    let avgPace: Double?        // 분/km
    let avgHeartRate: Int?      // bpm
    let calories: Double?       // kcal

    // 인터벌 설정
    let totalSets: Int?
    let sprintDistance: Int?
    let sprintPaceSeconds: Int?
    let recoveryPaceSeconds: Int?

    // 랩 기록
    let laps: [LapRequestDTO]?
}

// MARK: - Lap Request DTO
struct LapRequestDTO: Encodable {
    let number: Int
    let distance: Double
    let duration: Int           // 초
    let avgPace: Double         // 분/km
    let avgHeartRate: Int       // bpm
    let type: String            // NORMAL, SPRINT, RECOVERY
}
