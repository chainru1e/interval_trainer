import Foundation

// MARK: - Workout Response DTO
struct WorkoutResponseDTO: Decodable, Identifiable {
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
struct LapResponseDTO: Decodable, Identifiable {
    let id: Int
    let number: Int
    let distance: Double
    let duration: Int
    let avgPace: Double
    let avgHeartRate: Int
    let type: String?
}

// MARK: - Paginated Response
struct PaginatedResponse<T: Decodable>: Decodable, @unchecked Sendable {
    let content: [T]
    let pageable: PageInfo?
    let totalElements: Int?
    let totalPages: Int?

    struct PageInfo: Decodable, Sendable {
        let pageNumber: Int?
        let pageSize: Int?
    }
}

// MARK: - Convenience Extensions
extension WorkoutResponseDTO {
    var formattedDistance: String {
        guard let distance = distance else { return "0.0 km" }
        return String(format: "%.2f km", distance / 1000)
    }

    var formattedDuration: String {
        guard let duration = duration else { return "00:00" }
        let minutes = duration / 60
        let seconds = duration % 60
        if minutes >= 60 {
            let hours = minutes / 60
            let mins = minutes % 60
            return String(format: "%d:%02d:%02d", hours, mins, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    var formattedPace: String {
        guard let pace = avgPace, pace > 0 else { return "-'--\"" }
        let minutes = Int(pace)
        let seconds = Int((pace - Double(minutes)) * 60)
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    var workoutIcon: String {
        switch type {
        case "BASIC": return "figure.run"
        case "TRACK": return "oval"
        case "TREADMILL": return "figure.run.treadmill"
        case "INTERVAL_TRACK": return "repeat"
        default: return "figure.run"
        }
    }

    var workoutTypeName: String {
        switch type {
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
}
