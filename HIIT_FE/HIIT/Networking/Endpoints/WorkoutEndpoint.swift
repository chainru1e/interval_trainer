import Foundation

enum WorkoutEndpoint: APIEndpoint {
    case create(WorkoutRequestDTO)
    case list(page: Int, size: Int)
    case get(id: Int)
    case delete(id: Int)

    var path: String {
        switch self {
        case .create, .list:
            return "/api/workouts"
        case .get(let id), .delete(let id):
            return "/api/workouts/\(id)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .create: return .POST
        case .list, .get: return .GET
        case .delete: return .DELETE
        }
    }

    var body: Encodable? {
        switch self {
        case .create(let request):
            return request
        default:
            return nil
        }
    }

    var queryItems: [URLQueryItem]? {
        switch self {
        case .list(let page, let size):
            return [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "size", value: "\(size)")
            ]
        default:
            return nil
        }
    }
}
