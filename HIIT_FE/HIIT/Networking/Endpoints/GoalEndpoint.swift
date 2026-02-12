import Foundation

enum GoalEndpoint: APIEndpoint {
    case create(GoalRequestDTO)
    case getActive
    case getAll
    case update(id: Int, GoalRequestDTO)

    var path: String {
        switch self {
        case .create, .getActive:
            return "/api/goals"
        case .getAll:
            return "/api/goals/all"
        case .update(let id, _):
            return "/api/goals/\(id)"
        }
    }

    var method: HTTPMethod {
        switch self {
        case .create: return .POST
        case .getActive, .getAll: return .GET
        case .update: return .PUT
        }
    }

    var body: Encodable? {
        switch self {
        case .create(let request):
            return request
        case .update(_, let request):
            return request
        default:
            return nil
        }
    }
}
