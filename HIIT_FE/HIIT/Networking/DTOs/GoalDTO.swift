import Foundation

// MARK: - Goal Request DTO
struct GoalRequestDTO: Encodable {
    let type: String        // DISTANCE, DURATION, WORKOUT_COUNT
    let period: String      // DAILY, WEEKLY, MONTHLY
    let targetDistance: Double?
    let targetDuration: Int?
    let targetWorkoutCount: Int?
}

// MARK: - Goal Response DTO
struct GoalResponseDTO: Decodable, Identifiable {
    let id: Int
    let type: String
    let period: String
    let targetDistance: Double?
    let targetDuration: Int?
    let targetWorkoutCount: Int?
    let currentDistance: Double?
    let currentDuration: Int?
    let currentWorkoutCount: Int?
    let progressPercent: Double?
    let startDate: String?
    let endDate: String?
    let isCompleted: Bool?
}

// MARK: - Convenience Extensions
extension GoalResponseDTO {
    var goalTypeName: String {
        switch type {
        case "DISTANCE": return "거리"
        case "DURATION": return "시간"
        case "WORKOUT_COUNT": return "운동 횟수"
        default: return type
        }
    }

    var goalPeriodName: String {
        switch period {
        case "DAILY": return "일간"
        case "WEEKLY": return "주간"
        case "MONTHLY": return "월간"
        default: return period
        }
    }

    var goalIcon: String {
        switch type {
        case "DISTANCE": return "map"
        case "DURATION": return "clock"
        case "WORKOUT_COUNT": return "flame"
        default: return "target"
        }
    }

    var progress: Double {
        min((progressPercent ?? 0) / 100.0, 1.0)
    }

    var targetDisplay: String {
        switch type {
        case "DISTANCE":
            guard let target = targetDistance else { return "0 km" }
            return String(format: "%.1f km", target / 1000)
        case "DURATION":
            guard let target = targetDuration else { return "0분" }
            return "\(target / 60)분"
        case "WORKOUT_COUNT":
            guard let target = targetWorkoutCount else { return "0회" }
            return "\(target)회"
        default:
            return "-"
        }
    }

    var currentDisplay: String {
        switch type {
        case "DISTANCE":
            guard let current = currentDistance else { return "0 km" }
            return String(format: "%.1f km", current / 1000)
        case "DURATION":
            guard let current = currentDuration else { return "0분" }
            return "\(current / 60)분"
        case "WORKOUT_COUNT":
            guard let current = currentWorkoutCount else { return "0회" }
            return "\(current)회"
        default:
            return "-"
        }
    }
}
