import Foundation

// MARK: - WorkoutData → API DTO 변환
extension WorkoutData {
    func toRequestDTO() -> WorkoutRequestDTO {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]

        return WorkoutRequestDTO(
            type: type.apiValue,
            device: "WATCH",
            startTime: formatter.string(from: startDate),
            endTime: formatter.string(from: endDate),
            distance: totalDistance,
            duration: Int(totalDuration),
            avgPace: averagePace,
            avgHeartRate: averageHeartRate,
            calories: totalCalories,
            totalSets: intervalConfig?.totalSets,
            sprintDistance: intervalConfig?.sprintDistance,
            sprintPaceSeconds: intervalConfig?.sprintPaceSeconds,
            recoveryPaceSeconds: intervalConfig?.recoveryPaceSeconds,
            laps: laps.isEmpty ? nil : laps.map { $0.toRequestDTO() }
        )
    }
}

// MARK: - WorkoutType → 백엔드 enum 매핑
extension WorkoutType {
    var apiValue: String {
        switch self {
        case .basic: return "BASIC"
        case .track: return "TRACK"
        case .treadmill: return "TREADMILL"
        case .intervalTrack: return "INTERVAL_TRACK"
        }
    }
}

// MARK: - Lap → API DTO 변환
extension Lap {
    func toRequestDTO() -> LapRequestDTO {
        LapRequestDTO(
            number: number,
            distance: distance,
            duration: Int(duration),
            avgPace: averagePace,
            avgHeartRate: averageHeartRate,
            type: lapType?.apiValue ?? "NORMAL"
        )
    }
}

// MARK: - LapType → 백엔드 enum 매핑
extension LapType {
    var apiValue: String {
        switch self {
        case .sprint: return "SPRINT"
        case .recovery: return "RECOVERY"
        case .warmup, .cooldown, .normal: return "NORMAL"
        }
    }
}
