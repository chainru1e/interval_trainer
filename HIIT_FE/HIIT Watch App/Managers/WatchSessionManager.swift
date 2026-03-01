import Foundation
import WatchConnectivity

/// Watch 측 WCSession 매니저 — iPhone에서 보낸 인증 토큰을 수신
final class WatchSessionManager: NSObject, WCSessionDelegate {
    static let shared = WatchSessionManager()

    private override init() {
        super.init()
    }

    // MARK: - Session 활성화

    func activate() {
        guard WCSession.isSupported() else { return }
        WCSession.default.delegate = self
        WCSession.default.activate()
    }

    // MARK: - WCSessionDelegate

    func session(_ session: WCSession, activationDidCompleteWith activationState: WCSessionActivationState, error: Error?) {
        if let error = error {
            print("[WatchSession] Activation failed: \(error.localizedDescription)")
            return
        }
        print("[WatchSession] Activated: \(activationState.rawValue)")

        // 활성화 시 이미 받은 applicationContext 확인
        let context = session.receivedApplicationContext
        if !context.isEmpty {
            handleApplicationContext(context)
        }
    }

    /// iPhone에서 updateApplicationContext로 보낸 데이터 수신
    func session(_ session: WCSession, didReceiveApplicationContext applicationContext: [String: Any]) {
        print("[WatchSession] Received application context")
        handleApplicationContext(applicationContext)
    }

    /// iPhone에서 sendMessage로 보낸 데이터 수신
    func session(_ session: WCSession, didReceiveMessage message: [String : Any]) {
        handleSync(message)
    }

    /// iPhone에서 transferUserInfo로 보낸 데이터 수신
    func session(_ session: WCSession, didReceiveUserInfo userInfo: [String : Any] = [:]) {
        handleSync(userInfo)
    }

    // MARK: - Data Fields Sync (Watch → iPhone)

    func sendDataFieldsToPhone(_ fields: [DataFieldType]) {
        guard WCSession.default.activationState == .activated else { return }

        let fieldStrings = fields.map { $0.rawValue }
        let message: [String: Any] = [
            "action": "syncDataFields",
            "fields": fieldStrings
        ]

        if WCSession.default.isReachable {
            WCSession.default.sendMessage(message, replyHandler: nil) { error in
                print("[WatchSession] Failed to send data fields: \(error.localizedDescription)")
                WCSession.default.transferUserInfo(message)
            }
        } else {
            WCSession.default.transferUserInfo(message)
        }
    }

    // MARK: - Context 처리

    private func handleApplicationContext(_ context: [String: Any]) {
        guard let action = context["action"] as? String else { return }

        switch action {
        case "login":
            guard let accessToken = context["accessToken"] as? String,
                  let refreshToken = context["refreshToken"] as? String else {
                print("[WatchSession] Missing tokens in context")
                return
            }

            TokenManager.shared.saveTokens(accessToken: accessToken, refreshToken: refreshToken)

            if let userId = context["userId"] as? Int {
                TokenManager.shared.userId = userId
            }
            if let nickname = context["nickname"] as? String {
                TokenManager.shared.nickname = nickname
            }

            print("[WatchSession] Auth tokens saved from iPhone (userId: \(context["userId"] ?? "nil"))")

        case "logout":
            TokenManager.shared.clearTokens()
            print("[WatchSession] Logged out from iPhone")

        default:
            print("[WatchSession] Unknown action: \(action)")
        }
    }

    // MARK: - Sync Handler

    private func handleSync(_ context: [String: Any]) {
        guard let action = context["action"] as? String else { return }

        switch action {
        case "syncDataFields":
            guard let fieldStrings = context["fields"] as? [String] else { return }
            let fields = fieldStrings.compactMap { DataFieldType(rawValue: $0) }
            guard !fields.isEmpty else { return }
            DispatchQueue.main.async {
                AppSettings.shared.updateFieldsFromSync(fields)
            }
        default:
            break
        }
    }
}
