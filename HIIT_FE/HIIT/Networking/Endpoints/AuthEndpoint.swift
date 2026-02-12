import Foundation

enum AuthEndpoint: APIEndpoint {
    case loginWithApple(AuthRequestDTO)
    case refresh(token: String)

    var path: String {
        switch self {
        case .loginWithApple:
            return "/api/auth/apple"
        case .refresh:
            return "/api/auth/refresh"
        }
    }

    var method: HTTPMethod {
        .POST
    }

    var requiresAuth: Bool {
        false
    }

    var body: Encodable? {
        switch self {
        case .loginWithApple(let request):
            return request
        case .refresh(let token):
            return RefreshRequestDTO(refreshToken: token)
        }
    }
}
