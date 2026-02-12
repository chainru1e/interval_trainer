import SwiftUI

struct MyProfileView: View {
    @EnvironmentObject var authManager: AuthManager
    @EnvironmentObject var localStore: LocalStore
    @ObservedObject private var voiceManager = VoiceFeedbackManager.shared
    @State private var stats: TotalStats = .empty
    @State private var records: [PersonalRecordItem] = []

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: 24) {
                    // Profile Header
                    profileHeader

                    // Stats Summary
                    statsSection

                    // Personal Records
                    if !records.isEmpty {
                        recordsSection
                    }

                    // Voice Settings
                    voiceSettingsSection

                    // Sign Out
                    signOutButton

                    Spacer(minLength: 40)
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

    private var profileHeader: some View {
        VStack(spacing: 12) {
            ZStack {
                Circle()
                    .fill(Theme.Gradients.iceGradient)
                    .frame(width: 80, height: 80)

                Text(String(authManager.displayNickname.prefix(1)))
                    .font(Theme.Fonts.title(32))
                    .foregroundColor(.white)
            }

            Text(authManager.displayNickname)
                .font(Theme.Fonts.title())
                .foregroundColor(Theme.Colors.textPrimary)
        }
        .padding(.top)
    }

    private var statsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("전체 통계")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible())], spacing: 12) {
                statCard(label: "총 운동", value: "\(stats.totalWorkouts)회", color: Theme.Colors.neonOrange)
                statCard(label: "총 거리", value: stats.formattedDistance, color: Theme.Colors.neonCyan)
                statCard(label: "총 시간", value: stats.formattedDuration, color: Theme.Colors.neonGreen)
                statCard(label: "평균 페이스", value: stats.formattedPace, color: Theme.Colors.neonPurple)
            }
        }
    }

    private func statCard(label: String, value: String, color: Color) -> some View {
        VStack(spacing: 8) {
            Text(label)
                .font(Theme.Fonts.caption(12))
                .foregroundColor(Theme.Colors.textSecondary)

            Text(value)
                .font(Theme.Fonts.metricSmall(20))
                .foregroundColor(Theme.Colors.textPrimary)
                .shadow(color: color.opacity(0.3), radius: 6)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
        .glassBackground()
        .neonBorder(color, cornerRadius: Theme.Radius.medium)
    }

    private var recordsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("개인 기록 (PB)")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            ForEach(records) { record in
                HStack {
                    Text(record.distanceLabel)
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textPrimary)
                        .frame(width: 60, alignment: .leading)

                    Spacer()

                    if record.hasBest {
                        VStack(alignment: .trailing, spacing: 2) {
                            Text(record.formattedPace)
                                .font(Theme.Fonts.metricSmall(18))
                                .foregroundColor(Theme.Colors.neonGreen)

                            Text(record.formattedDate)
                                .font(Theme.Fonts.caption(10))
                                .foregroundColor(Theme.Colors.textTertiary)
                        }
                    } else {
                        Text("-'--\"")
                            .font(Theme.Fonts.metricSmall(18))
                            .foregroundColor(Theme.Colors.textTertiary)
                    }
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .glassBackground(cornerRadius: Theme.Radius.small)
            }
        }
    }

    // MARK: - Voice Settings

    private var voiceSettingsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("음성 안내")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            VStack(spacing: 0) {
                // 음성 피드백 ON/OFF
                HStack {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.neonCyan)
                        .frame(width: 28)

                    Text("음성 피드백")
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Spacer()

                    Toggle("", isOn: $voiceManager.isEnabled)
                        .tint(Theme.Colors.neonCyan)
                        .labelsHidden()
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)

                Divider()
                    .background(Theme.Colors.surfaceLight)

                // 언어 선택
                HStack {
                    Image(systemName: "globe")
                        .font(.system(size: 16))
                        .foregroundColor(Theme.Colors.neonPurple)
                        .frame(width: 28)

                    Text("언어")
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Spacer()

                    Picker("", selection: $voiceManager.language) {
                        ForEach(VoiceLanguage.allCases, id: \.self) { lang in
                            Text(lang.displayName).tag(lang)
                        }
                    }
                    .pickerStyle(.segmented)
                    .frame(width: 150)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
            }
            .glassBackground()

            Text("러닝 중 거리, 페이스, 랩 정보를 음성으로 안내합니다")
                .font(Theme.Fonts.caption(12))
                .foregroundColor(Theme.Colors.textTertiary)
        }
    }

    private var signOutButton: some View {
        Button {
            authManager.signOut()
        } label: {
            HStack {
                Image(systemName: "rectangle.portrait.and.arrow.right")
                Text("로그아웃")
            }
            .font(Theme.Fonts.body(15))
            .foregroundColor(Theme.Colors.neonRed)
            .frame(maxWidth: .infinity)
            .frame(height: 48)
            .glassBackground()
        }
    }

    private func loadProfile() {
        stats = localStore.getTotalStats()
        records = localStore.getPersonalRecords()
    }
}
