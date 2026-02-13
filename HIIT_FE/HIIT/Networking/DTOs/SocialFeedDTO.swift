import Foundation

// MARK: - 소셜 피드 아이템
struct SocialFeedItem: Decodable, Identifiable, Sendable {
    let workoutId: Int
    let user: SocialUserInfo
    let workoutType: String
    let device: String
    let startTime: String
    let distance: Double?
    let duration: Int?
    let avgPace: Double?
    let avgHeartRate: Int?
    let calories: Double?
    let totalSets: Int?

    var id: Int { workoutId }

    // 포맷팅 헬퍼
    var formattedDistance: String {
        guard let d = distance else { return "-" }
        return String(format: "%.2f km", d / 1000)
    }

    var formattedDuration: String {
        guard let d = duration else { return "-" }
        let min = d / 60
        let sec = d % 60
        return String(format: "%d:%02d", min, sec)
    }

    var formattedPace: String {
        guard let p = avgPace, p > 0 else { return "-" }
        let min = Int(p)
        let sec = Int((p - Double(min)) * 60)
        return String(format: "%d'%02d\"", min, sec)
    }

    var workoutTypeName: String {
        switch workoutType {
        case "INTERVAL_TRACK": return "인터벌"
        case "BASIC": return "야외 러닝"
        case "TRACK": return "트랙"
        case "TREADMILL": return "트레드밀"
        default: return workoutType
        }
    }
}

// MARK: - 소셜 유저 정보
struct SocialUserInfo: Decodable, Sendable {
    let id: Int
    let nickname: String
    let profileImageUrl: String?
}

// MARK: - 유저 프로필 응답
struct UserProfileResponse: Decodable, Sendable {
    let id: Int
    let nickname: String
    let profileImageUrl: String?
    let email: String?
    let authProvider: String?
    let isWorkoutVisible: Bool?
}
