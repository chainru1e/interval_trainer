import Foundation

final class TokenManager {
    static let shared = TokenManager()

    private let accessTokenKey = "com.hiit.accessToken"
    private let refreshTokenKey = "com.hiit.refreshToken"

    private init() {}

    var accessToken: String? {
        KeychainHelper.load(key: accessTokenKey)
    }

    var refreshToken: String? {
        KeychainHelper.load(key: refreshTokenKey)
    }

    var isAuthenticated: Bool {
        accessToken != nil
    }

    func saveTokens(accessToken: String, refreshToken: String) {
        KeychainHelper.save(key: accessTokenKey, value: accessToken)
        KeychainHelper.save(key: refreshTokenKey, value: refreshToken)
    }

    func clearTokens() {
        KeychainHelper.delete(key: accessTokenKey)
        KeychainHelper.delete(key: refreshTokenKey)
    }
}
