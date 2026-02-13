import Foundation

enum AuthEndpoint: APIEndpoint {
    case loginWithApple(AuthRequestDTO)
    case loginWithNaver(SocialAuthRequest)
    case loginWithKakao(SocialAuthRequest)
    case loginWithGoogle(SocialAuthRequest)
    case refresh(token: String)

    var path: String {
        switch self {
        case .loginWithApple:
            return "/api/auth/apple"
        case .loginWithNaver:
            return "/api/auth/naver"
        case .loginWithKakao:
            return "/api/auth/kakao"
        case .loginWithGoogle:
            return "/api/auth/google"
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
        case .loginWithNaver(let request),
             .loginWithKakao(let request),
             .loginWithGoogle(let request):
            return request
        case .refresh(let token):
            return RefreshRequestDTO(refreshToken: token)
        }
    }
}
