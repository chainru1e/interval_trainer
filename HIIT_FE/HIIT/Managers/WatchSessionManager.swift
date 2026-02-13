import Foundation
import WatchConnectivity

/// iPhone → Apple Watch 간 인증 토큰 동기화 매니저
final class WatchSessionManager: NSObject, WCSessionDelegate {
    static let shared = WatchSessionManager()

    private override init() {
        super.init()
    }

    // MARK: - Session 활성화

    func activate() {
        guard WCSession.isSupported() else {
            print("[WatchSession] WCSession not supported on this device")
            return
        }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: - 토큰 전송 (iPhone → Watch)

    /// 로그인 성공 후 Watch에 토큰 전송
    func sendAuthToWatch() {
        guard WCSession.default.activationState == .activated else {
            print("[WatchSession] Session not activated yet")
            return
        }

        let tokenManager = TokenManager.shared
        guard let accessToken = tokenManager.accessToken,
              let refreshToken = tokenManager.refreshToken else {
            print("[WatchSession] No tokens to send")
            return
        }

        var context: [String: Any] = [
            "action": "login",
            "accessToken": accessToken,
            "refreshToken": refreshToken
        ]

        if let userId = tokenManager.userId {
            context["userId"] = userId
        }
        if let nickname = tokenManager.nickname {
            context["nickname"] = nickname
        }

        do {
            try WCSession.default.updateApplicationContext(context)
            print("[WatchSession] Auth tokens sent to Watch")
        } catch {
            print("[WatchSession] Failed to send auth: \(error.localizedDescription)")
        }
    }

    /// 로그아웃 시 Watch에 토큰 삭제 요청
    func sendLogoutToWatch() {
        guard WCSession.default.activationState == .activated else { return }

        do {
            try WCSession.default.updateApplicationContext(["action": "logout"])
            print("[WatchSession] Logout sent to Watch")
        } catch {
            print("[WatchSession] Failed to send logout: \(error.localizedDescription)")
        }
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("[WatchSession] Activation failed: \(error.localizedDescription)")
            return
        }
        print("[WatchSession] Activated: \(activationState.rawValue)")

        // 이미 로그인 상태면 Watch에 토큰 재전송
        if TokenManager.shared.isAuthenticated {
            sendAuthToWatch()
        }
    }

    func sessionDidBecomeInactive(_ session: WCSession) {
        print("[WatchSession] Session became inactive")
    }

    func sessionDidDeactivate(_ session: WCSession) {
        print("[WatchSession] Session deactivated, reactivating...")
        WCSession.default.activate()
    }
}
