import Foundation

enum FollowEndpoint: APIEndpoint {
    case follow(userId: Int)
    case unfollow(userId: Int)
    case followers(page: Int, size: Int)
    case following(page: Int, size: Int)
    case count
    case status(userId: Int)

    var path: String {
        switch self {
        case .follow(let userId), .unfollow(let userId):
            return "/api/follows/\(userId)"
        case .followers:
            return "/api/follows/followers"
        case .following:
            return "/api/follows/following"
        case .count:
            return "/api/follows/count"
        case .status(let userId):
            return "/api/follows/status/\(userId)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .follow: return .POST
        case .unfollow: return .DELETE
        case .followers, .following, .count, .status: return .GET
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .followers(let page, let size), .following(let page, let size):
            return [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "size", value: "\(size)")
            ]
        default:
            return nil
        }
    }
}
