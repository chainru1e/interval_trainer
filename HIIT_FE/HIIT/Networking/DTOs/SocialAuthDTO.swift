import Foundation

// MARK: - 소셜 로그인 요청
struct SocialAuthRequest: Encodable {
    let accessToken: String
    let nickname: String?

    init(accessToken: String, nickname: String? = nil) {
        self.accessToken = accessToken
        self.nickname = nickname
    }
}
