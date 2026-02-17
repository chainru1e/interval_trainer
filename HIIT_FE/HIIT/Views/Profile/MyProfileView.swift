import SwiftUI

struct MyProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var localStore: LocalStore
    @ObservedObject private var voiceManager = VoiceFeedbackManager.shared
    @State private var isWorkoutVisible: Bool = true
    @State private var isLoadingVisibility = false

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Theme.Layout.spacingXL) {
                    // Profile Header
                    profileHeader

                    // Social Visibility
                    visibilitySection

                    // Voice Settings
                    voiceSettingsSection

                    // Language Settings
                    languageSettingsSection

                    // Sign Out
                    signOutButton

                    Spacer(minLength: Theme.Layout.spacingHuge)
                }
                .padding()
            }
        }
        .navigationTitle("프로필")
        .toolbarColorScheme(.dark, for: .navigationBar)
        .onAppear {
            loadProfile()
        }
    }

    // MARK: - Profile Header

    private var profileHeader: some View {
        VStack(spacing: Theme.Layout.spacingM) {
            ZStack {
                Circle()
                    .fill(Theme.Gradients.iceGradient)
                    .frame(width: Theme.Layout.avatarLarge, height: Theme.Layout.avatarLarge)

                Text(String(authManager.displayNickname.prefix(1)))
                    .font(Theme.Fonts.title(Theme.FontSize.metric))
                    .foregroundColor(.white)
            }

            Text(authManager.displayNickname)
                .font(Theme.Fonts.title())
                .foregroundColor(Theme.Colors.textPrimary)

        }
        .padding(.top)
    }

    // MARK: - Visibility Section

    private var visibilitySection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("소셜")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "eye.fill")
                        .font(.system(size: Theme.FontSize.body))
                        .foregroundColor(Theme.Colors.neonGreen)
                        .frame(width: Theme.Layout.settingIconWidth)

                    VStack(alignment: .leading, spacing: Theme.Layout.spacingXXS) {
                        Text("운동 기록 공개")
                            .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                            .foregroundColor(Theme.Colors.textPrimary)

                        Text("친구의 소셜 피드에 내 운동이 표시됩니다")
                            .font(Theme.Fonts.caption(Theme.FontSize.caption))
                            .foregroundColor(Theme.Colors.textTertiary)
                    }

                    Spacer()

                    if isLoadingVisibility {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: Theme.Colors.neonGreen))
                    } else {
                        Toggle("", isOn: $isWorkoutVisible)
                            .tint(Theme.Colors.neonGreen)
                            .labelsHidden()
                            .onChange(of: isWorkoutVisible) { _, newValue in
                                toggleVisibility(newValue)
                            }
                    }
                }
                .padding(.horizontal, Theme.Layout.spacingL)
                .padding(.vertical, Theme.Layout.spacingCardInner)
            }
            .glassBackground()
        }
    }

    // MARK: - Voice Settings

    private var voiceSettingsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("음성 안내")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            VStack(spacing: 0) {
                // 음성 피드백 ON/OFF
                HStack {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: Theme.FontSize.body))
                        .foregroundColor(Theme.Colors.neonCyan)
                        .frame(width: Theme.Layout.settingIconWidth)

                    Text("음성 피드백")
                        .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Spacer()

                    Toggle("", isOn: $voiceManager.isEnabled)
                        .tint(Theme.Colors.neonCyan)
                        .labelsHidden()
                }
                .padding(.horizontal, Theme.Layout.spacingL)
                .padding(.vertical, Theme.Layout.spacingCardInner)
            }
            .glassBackground()

            Text("러닝 중 거리, 페이스, 랩 정보를 음성으로 안내합니다")
                .font(Theme.Fonts.caption(Theme.FontSize.caption))
                .foregroundColor(Theme.Colors.textTertiary)
        }
    }

    // MARK: - Language Settings

    private var languageSettingsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Text("언어")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            VStack(spacing: 0) {
                HStack {
                    Image(systemName: "globe")
                        .font(.system(size: Theme.FontSize.body))
                        .foregroundColor(Theme.Colors.neonPurple)
                        .frame(width: Theme.Layout.settingIconWidth)

                    Text("음성 언어")
                        .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Spacer()

                    Picker("", selection: $voiceManager.language) {
                        ForEach(VoiceLanguage.allCases, id: \.self) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: Theme.Layout.scaled(200))
                }
                .padding(.horizontal, Theme.Layout.spacingL)
                .padding(.vertical, Theme.Layout.spacingCardInner)
            }
            .glassBackground()

            Text(languageDescription)
                .font(Theme.Fonts.caption(Theme.FontSize.caption))
                .foregroundColor(Theme.Colors.textTertiary)
        }
    }

    private var languageDescription: String {
        switch voiceManager.language {
        case .system:
            let isKo = voiceManager.language.isKorean
            return "시스템 언어 설정을 따릅니다 (현재: \(isKo ? "한국어" : "English"))"
        case .korean:
            return "음성 안내가 한국어로 제공됩니다"
        case .english:
            return "Voice feedback will be in English"
        }
    }

    // MARK: - Sign Out

    private var signOutButton: some View {
        Button {
            authManager.signOut()
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("로그아웃")
            }
            .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
            .foregroundColor(Theme.Colors.neonRed)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Layout.guestButtonHeight)
            .glassBackground()
        }
    }

    // MARK: - Data Loading

    private func loadProfile() {
        // Load visibility from backend if logged in
        guard authManager.isAuthenticated, !authManager.isGuest else { return }

        Task {
            do {
                let profile = try await APIClient.shared.request(
                    SocialEndpoint.myProfile,
                    responseType: UserProfileResponse.self
                )
                await MainActor.run {
                    isWorkoutVisible = profile.isWorkoutVisible ?? true
                }
            } catch {
                print("[MyProfileView] Profile load failed: \(error)")
            }
        }
    }

    private func toggleVisibility(_ visible: Bool) {
        guard authManager.isAuthenticated, !authManager.isGuest else { return }
        isLoadingVisibility = true

        Task {
            do {
                try await APIClient.shared.requestVoid(
                    SocialEndpoint.toggleVisibility(visible: visible)
                )
                await MainActor.run {
                    isLoadingVisibility = false
                }
            } catch {
                await MainActor.run {
                    isWorkoutVisible = !visible // revert
                    isLoadingVisibility = false
                }
                print("[MyProfileView] Toggle visibility failed: \(error)")
            }
        }
    }
}
