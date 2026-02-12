import Foundation
import SwiftData

@Model
final class WorkoutRecord {
    var id: UUID
    var serverId: Int?
    var workoutType: String
    var startDate: Date
    var endDate: Date
    var totalDistance: Double
    var totalDuration: Double
    var averagePace: Double
    var averageHeartRate: Int
    var totalCalories: Double
    var device: String
    var syncStatus: String
    var lapsData: Data?

    init(
        id: UUID = UUID(),
        serverId: Int? = nil,
        workoutType: String,
        startDate: Date,
        endDate: Date,
        totalDistance: Double,
        totalDuration: Double,
        averagePace: Double,
        averageHeartRate: Int,
        totalCalories: Double,
        device: String = "IPHONE",
        syncStatus: String = "pending",
        laps: [LapRecord] = []
    ) {
        self.id = id
        self.serverId = serverId
        self.workoutType = workoutType
        self.startDate = startDate
        self.endDate = endDate
        self.totalDistance = totalDistance
        self.totalDuration = totalDuration
        self.averagePace = averagePace
        self.averageHeartRate = averageHeartRate
        self.totalCalories = totalCalories
        self.device = device
        self.syncStatus = syncStatus
        self.lapsData = try? JSONEncoder().encode(laps)
    }

    // MARK: - Laps (Codable via Data)
    var laps: [LapRecord] {
        get {
            guard let data = lapsData else { return [] }
            return (try? JSONDecoder().decode([LapRecord].self, from: data)) ?? []
        }
        set {
            lapsData = try? JSONEncoder().encode(newValue)
        }
    }

    // MARK: - Computed Helpers
    var formattedDistance: String {
        String(format: "%.2f km", totalDistance / 1000.0)
    }

    var formattedDuration: String {
        let h = Int(totalDuration) / 3600
        let m = (Int(totalDuration) % 3600) / 60
        let s = Int(totalDuration) % 60
        if h > 0 {
            return String(format: "%d:%02d:%02d", h, m, s)
        }
        return String(format: "%02d:%02d", m, s)
    }

    var formattedPace: String {
        guard averagePace > 0 && averagePace < 100 else { return "--'--\"" }
        let minutes = Int(averagePace)
        let seconds = Int((averagePace - Double(minutes)) * 60)
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    var workoutIcon: String {
        switch workoutType {
        case "BASIC": return "figure.run"
        case "TRACK": return "oval"
        case "TREADMILL": return "figure.run.treadmill"
        case "INTERVAL_TRACK": return "bolt.fill"
        default: return "figure.run"
        }
    }

    var workoutTypeName: String {
        switch workoutType {
        case "BASIC": return "야외 러닝"
        case "TRACK": return "트랙 러닝"
        case "TREADMILL": return "트레드밀"
        case "INTERVAL_TRACK": return "인터벌"
        default: return "러닝"
        }
    }

    var isFromWatch: Bool {
        device == "WATCH"
    }

    var isPending: Bool {
        syncStatus == "pending"
    }
}

// MARK: - Lap Record (Codable)
struct LapRecord: Codable, Identifiable {
    var id: UUID = UUID()
    var number: Int
    var distance: Double
    var duration: Double
    var averagePace: Double
    var averageHeartRate: Int
    var lapType: String?

    var isSprintLap: Bool { lapType == "SPRINT" }
    var isRecoveryLap: Bool { lapType == "RECOVERY" }

    var formattedPace: String {
        guard averagePace > 0 && averagePace < 100 else { return "--'--\"" }
        let minutes = Int(averagePace)
        let seconds = Int((averagePace - Double(minutes)) * 60)
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    var formattedDuration: String {
        let m = Int(duration) / 60
        let s = Int(duration) % 60
        return String(format: "%d:%02d", m, s)
    }

    var formattedDistance: String {
        if distance >= 1000 {
            return String(format: "%.2f km", distance / 1000.0)
        }
        return String(format: "%.0f m", distance)
    }
}
