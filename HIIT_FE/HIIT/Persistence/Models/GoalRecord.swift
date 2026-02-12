import Foundation
import SwiftData

@Model
final class GoalRecord {
    var id: UUID
    var serverId: Int?
    var goalType: String        // "DISTANCE", "DURATION", "WORKOUT_COUNT"
    var targetValue: Double
    var currentValue: Double
    var startDate: Date
    var endDate: Date
    var isCompleted: Bool
    var syncStatus: String

    init(
        id: UUID = UUID(),
        serverId: Int? = nil,
        goalType: String,
        targetValue: Double,
        currentValue: Double = 0,
        startDate: Date = Date(),
        endDate: Date = Calendar.current.date(byAdding: .month, value: 1, to: Date()) ?? Date(),
        isCompleted: Bool = false,
        syncStatus: String = "pending"
    ) {
        self.id = id
        self.serverId = serverId
        self.goalType = goalType
        self.targetValue = targetValue
        self.currentValue = currentValue
        self.startDate = startDate
        self.endDate = endDate
        self.isCompleted = isCompleted
        self.syncStatus = syncStatus
    }

    // MARK: - Computed
    var progress: Double {
        guard targetValue > 0 else { return 0 }
        return min(currentValue / targetValue, 1.0)
    }

    var progressPercent: Int {
        Int(progress * 100)
    }

    var goalTypeName: String {
        switch goalType {
        case "DISTANCE": return "거리"
        case "DURATION": return "시간"
        case "WORKOUT_COUNT": return "운동 횟수"
        default: return goalType
        }
    }

    var goalIcon: String {
        switch goalType {
        case "DISTANCE": return "map"
        case "DURATION": return "clock"
        case "WORKOUT_COUNT": return "flame.fill"
        default: return "target"
        }
    }

    var formattedTarget: String {
        switch goalType {
        case "DISTANCE": return String(format: "%.1f km", targetValue / 1000.0)
        case "DURATION": return String(format: "%.0f분", targetValue / 60.0)
        case "WORKOUT_COUNT": return String(format: "%.0f회", targetValue)
        default: return "\(targetValue)"
        }
    }

    var formattedCurrent: String {
        switch goalType {
        case "DISTANCE": return String(format: "%.1f km", currentValue / 1000.0)
        case "DURATION": return String(format: "%.0f분", currentValue / 60.0)
        case "WORKOUT_COUNT": return String(format: "%.0f회", currentValue)
        default: return "\(currentValue)"
        }
    }

    var isActive: Bool {
        !isCompleted && endDate > Date()
    }
}
