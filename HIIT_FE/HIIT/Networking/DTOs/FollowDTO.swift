import Foundation

// MARK: - Follow Response DTO
struct FollowResponseDTO: Decodable, Identifiable, Sendable {
    let userId: Int
    let nickname: String?
    let profileImageUrl: String?
    let followedAt: String?

    var id: Int { userId }
}

// MARK: - Follow Count Response DTO
struct FollowCountResponseDTO: Decodable, Sendable {
    let followerCount: Int
    let followingCount: Int
}

// MARK: - Follow Status Response
struct FollowStatusResponseDTO: Decodable, Sendable {
    let isFollowing: Bool
}
