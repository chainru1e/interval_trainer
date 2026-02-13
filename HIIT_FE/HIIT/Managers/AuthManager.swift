import Foundation
import Combine
import AuthenticationServices
import SwiftUI

@MainActor
final class AuthManager: NSObject, ObservableObject {
    @Published var isAuthenticated = false
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var isOfflineMode = false

    private let tokenManager = TokenManager.shared

    // 로컬 인증 저장 키
    private static let localAppleUserKey = "hiit_apple_user_id"
    private static let localNicknameKey = "hiit_local_nickname"
    private static let isGuestKey = "hiit_is_guest"

    override init() {
        super.init()
        if tokenManager.isAuthenticated {
            isAuthenticated = true
            isOfflineMode = false
        } else if UserDefaults.standard.string(forKey: Self.localAppleUserKey) != nil
                    || UserDefaults.standard.bool(forKey: Self.isGuestKey) {
            isAuthenticated = true
            isOfflineMode = true
        }
    }

    // MARK: - Apple Sign In
    func signInWithApple() {
        let request = ASAuthorizationAppleIDProvider().createRequest()
        request.requestedScopes = [.fullName, .email]

        let controller = ASAuthorizationController(authorizationRequests: [request])
        controller.delegate = self
        controller.presentationContextProvider = self
        controller.performRequests()
        isLoading = true
    }

    // MARK: - 소셜 로그인 (네이버, 카카오, 구글)

    /// 소셜 로그인 공통 처리: 각 SDK에서 받은 토큰으로 백엔드 인증
    func signInWithSocialProvider(provider: String, accessToken: String) {
        isLoading = true
        errorMessage = nil

        Task {
            do {
                let request = SocialAuthRequest(accessToken: accessToken)

                let endpoint: AuthEndpoint
                switch provider {
                case "NAVER":
                    endpoint = .loginWithNaver(request)
                case "KAKAO":
                    endpoint = .loginWithKakao(request)
                case "GOOGLE":
                    endpoint = .loginWithGoogle(request)
                default:
                    throw APIError.invalidResponse
                }

                let response = try await APIClient.shared.request(
                    endpoint,
                    responseType: AuthResponseDTO.self
                )

                tokenManager.saveTokens(
                    accessToken: response.accessToken,
                    refreshToken: response.refreshToken
                )
                tokenManager.saveUser(
                    id: response.user.id,
                    nickname: response.user.nickname
                )

                isAuthenticated = true
                isOfflineMode = false
                isLoading = false
                errorMessage = nil

                // Watch에 토큰 전송
                WatchSessionManager.shared.sendAuthToWatch()
            } catch {
                print("[AuthManager] \(provider) 로그인 실패: \(error.localizedDescription)")
                isLoading = false
                errorMessage = "\(provider) 로그인에 실패했습니다"
            }
        }
    }

    // MARK: - 게스트 로그인
    func signInAsGuest() {
        UserDefaults.standard.set(true, forKey: Self.isGuestKey)
        UserDefaults.standard.set("게스트", forKey: Self.localNicknameKey)
        isAuthenticated = true
        isOfflineMode = true
        errorMessage = nil
    }

    // MARK: - Sign Out
    func signOut() {
        tokenManager.clearTokens()
        UserDefaults.standard.removeObject(forKey: Self.localAppleUserKey)
        UserDefaults.standard.removeObject(forKey: Self.localNicknameKey)
        UserDefaults.standard.removeObject(forKey: Self.isGuestKey)
        isAuthenticated = false
        isOfflineMode = false

        // Watch에 로그아웃 전송
        WatchSessionManager.shared.sendLogoutToWatch()
    }

    // MARK: - Send token to backend
    private func authenticateWithBackend(identityToken: String, fullName: String?, appleUserId: String) async {
        do {
            let request = AuthRequestDTO(
                identityToken: identityToken,
                nickname: fullName
            )

            let response = try await APIClient.shared.request(
                AuthEndpoint.loginWithApple(request),
                responseType: AuthResponseDTO.self
            )

            tokenManager.saveTokens(
                accessToken: response.accessToken,
                refreshToken: response.refreshToken
            )
            tokenManager.saveUser(
                id: response.user.id,
                nickname: response.user.nickname
            )

            isAuthenticated = true
            isOfflineMode = false
            isLoading = false
            errorMessage = nil

            // Watch에 토큰 전송
            WatchSessionManager.shared.sendAuthToWatch()
        } catch {
            // 백엔드 실패 시 오프라인 모드로 fallback
            print("[AuthManager] 백엔드 인증 실패, 오프라인 모드 진입: \(error.localizedDescription)")
            saveLocalAuth(appleUserId: appleUserId, nickname: fullName)
            isAuthenticated = true
            isOfflineMode = true
            isLoading = false
            errorMessage = nil
        }
    }

    // MARK: - 로컬 인증 저장
    private func saveLocalAuth(appleUserId: String, nickname: String?) {
        UserDefaults.standard.set(appleUserId, forKey: Self.localAppleUserKey)
        if let nickname = nickname {
            UserDefaults.standard.set(nickname, forKey: Self.localNicknameKey)
        }
    }

    /// 현재 닉네임 (서버 or 로컬)
    var displayNickname: String {
        if let serverNickname = tokenManager.nickname, !serverNickname.isEmpty {
            return serverNickname
        }
        return UserDefaults.standard.string(forKey: Self.localNicknameKey) ?? "러너"
    }

    /// 게스트 여부
    var isGuest: Bool {
        UserDefaults.standard.bool(forKey: Self.isGuestKey)
    }
}

// MARK: - ASAuthorizationControllerDelegate
extension AuthManager: ASAuthorizationControllerDelegate {
    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithAuthorization authorization: ASAuthorization
    ) {
        guard let credential = authorization.credential as? ASAuthorizationAppleIDCredential,
              let identityTokenData = credential.identityToken,
              let identityToken = String(data: identityTokenData, encoding: .utf8) else {
            Task { @MainActor in
                self.isLoading = false
                self.errorMessage = "Apple 인증 정보를 가져올 수 없습니다"
            }
            return
        }

        let appleUserId = credential.user

        let fullName: String? = {
            if let givenName = credential.fullName?.givenName,
               let familyName = credential.fullName?.familyName {
                return "\(familyName)\(givenName)"
            }
            return credential.fullName?.givenName ?? credential.fullName?.familyName
        }()

        Task { @MainActor in
            await authenticateWithBackend(
                identityToken: identityToken,
                fullName: fullName,
                appleUserId: appleUserId
            )
        }
    }

    nonisolated func authorizationController(
        controller: ASAuthorizationController,
        didCompleteWithError error: Error
    ) {
        Task { @MainActor in
            self.isLoading = false
            if (error as? ASAuthorizationError)?.code != .canceled {
                self.errorMessage = "Apple 로그인 실패"
            }
        }
    }
}

// MARK: - ASAuthorizationControllerPresentationContextProviding
extension AuthManager: ASAuthorizationControllerPresentationContextProviding {
    nonisolated func presentationAnchor(for controller: ASAuthorizationController) -> ASPresentationAnchor {
        MainActor.assumeIsolated {
            guard let scene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
                  let window = scene.windows.first(where: { $0.isKeyWindow }) else {
                let fallbackScene = UIApplication.shared.connectedScenes.first as! UIWindowScene
                return UIWindow(windowScene: fallbackScene)
            }
            return window
        }
    }
}
