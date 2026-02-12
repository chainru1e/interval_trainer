import Foundation

final class TokenManager: @unchecked Sendable {
    static let shared = TokenManager()

    private let accessTokenKey = "com.hiit.accessToken"
    private let refreshTokenKey = "com.hiit.refreshToken"
    private let userIdKey = "com.hiit.userId"
    private let nicknameKey = "com.hiit.nickname"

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

    var userId: Int? {
        get { UserDefaults.standard.integer(forKey: userIdKey) }
        set {
            if let newValue {
                UserDefaults.standard.set(newValue, forKey: userIdKey)
            } else {
                UserDefaults.standard.removeObject(forKey: userIdKey)
            }
        }
    }

    var nickname: String? {
        get { UserDefaults.standard.string(forKey: nicknameKey) }
        set { UserDefaults.standard.set(newValue, forKey: nicknameKey) }
    }

    func saveTokens(accessToken: String, refreshToken: String) {
        KeychainHelper.save(key: accessTokenKey, value: accessToken)
        KeychainHelper.save(key: refreshTokenKey, value: refreshToken)
    }

    func saveUser(id: Int, nickname: String?) {
        userId = id
        self.nickname = nickname
    }

    func clearTokens() {
        KeychainHelper.delete(key: accessTokenKey)
        KeychainHelper.delete(key: refreshTokenKey)
        userId = nil
        nickname = nil
    }
}
