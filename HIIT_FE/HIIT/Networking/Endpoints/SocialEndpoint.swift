import Foundation

enum SocialEndpoint: APIEndpoint {
    case feed(page: Int, size: Int)
    case toggleVisibility(visible: Bool)
    case myProfile

    var path: String {
        switch self {
        case .feed:
            return "/api/social/feed"
        case .toggleVisibility:
            return "/api/users/me/visibility"
        case .myProfile:
            return "/api/users/me/profile"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .feed, .myProfile:
            return .GET
        case .toggleVisibility:
            return .PUT
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .feed(let page, let size):
            return [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "size", value: "\(size)")
            ]
        default:
            return nil
        }
    }

    var body: Encodable? {
        switch self {
        case .toggleVisibility(let visible):
            return ["visible": visible]
        default:
            return nil
        }
    }
}
