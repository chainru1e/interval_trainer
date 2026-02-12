import Foundation

// MARK: - Stats Response DTO
struct StatsResponseDTO: Decodable {
    let totalWorkouts: Int?
    let totalDistance: Double?
    let totalDuration: Int?
    let avgPace: Double?
    let periodWorkouts: Int?
    let periodDistance: Double?
    let periodDuration: Int?
}

// MARK: - Personal Record DTO
struct PersonalRecordDTO: Decodable {
    let distance: String        // "1km", "5km", "10km", "half", "full"
    let bestPace: Double?
    let formattedPace: String?
}

// MARK: - Convenience Extensions
extension StatsResponseDTO {
    var formattedTotalDistance: String {
        guard let d = totalDistance else { return "0.0 km" }
        return String(format: "%.1f km", d / 1000)
    }

    var formattedTotalDuration: String {
        guard let dur = totalDuration else { return "0시간" }
        let hours = dur / 3600
        let minutes = (dur % 3600) / 60
        if hours > 0 {
            return "\(hours)시간 \(minutes)분"
        }
        return "\(minutes)분"
    }

    var formattedAvgPace: String {
        guard let pace = avgPace, pace > 0 else { return "-'--\"" }
        let minutes = Int(pace)
        let seconds = Int((pace - Double(minutes)) * 60)
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    var formattedPeriodDistance: String {
        guard let d = periodDistance else { return "0.0 km" }
        return String(format: "%.1f km", d / 1000)
    }
}

extension PersonalRecordDTO {
    var distanceLabel: String {
        switch distance {
        case "1km": return "1 KM"
        case "5km": return "5 KM"
        case "10km": return "10 KM"
        case "half": return "하프"
        case "full": return "풀"
        default: return distance.uppercased()
        }
    }

    var medalColor: String {
        switch distance {
        case "1km": return "neonCyan"
        case "5km": return "neonGreen"
        case "10km": return "neonOrange"
        case "half": return "neonPurple"
        case "full": return "neonRed"
        default: return "neonCyan"
        }
    }
}
