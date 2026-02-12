import Foundation

// MARK: - View용 계산 결과 구조체

struct WeeklyStats {
    var totalDistance: Double = 0
    var totalDuration: Double = 0
    var workoutCount: Int = 0
    var dailyDistances: [Double] = Array(repeating: 0, count: 7) // [월~일]

    static let empty = WeeklyStats()
}

struct TotalStats {
    var totalWorkouts: Int = 0
    var totalDistance: Double = 0
    var totalDuration: Double = 0
    var averagePace: Double = 0

    var formattedDistance: String {
        String(format: "%.1f km", totalDistance / 1000.0)
    }

    var formattedDuration: String {
        let h = Int(totalDuration) / 3600
        let m = (Int(totalDuration) % 3600) / 60
        if h > 0 {
            return String(format: "%dh %dm", h, m)
        }
        return String(format: "%dm", m)
    }

    var formattedPace: String {
        guard averagePace > 0 && averagePace < 100 else { return "--'--\"" }
        let minutes = Int(averagePace)
        let seconds = Int((averagePace - Double(minutes)) * 60)
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    static let empty = TotalStats()
}

struct PersonalRecordItem: Identifiable {
    let id = UUID()
    var distanceLabel: String   // "1km", "5km", "10km", "하프", "풀"
    var distanceMeters: Double  // 1000, 5000, 10000, 21097.5, 42195
    var bestPace: Double?       // nil이면 기록 없음
    var bestDate: Date?

    var hasBest: Bool { bestPace != nil }

    var formattedPace: String {
        guard let pace = bestPace, pace > 0 && pace < 100 else { return "--'--\"" }
        let minutes = Int(pace)
        let seconds = Int((pace - Double(minutes)) * 60)
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    var formattedDate: String {
        guard let date = bestDate else { return "-" }
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy.MM.dd"
        return formatter.string(from: date)
    }
}
