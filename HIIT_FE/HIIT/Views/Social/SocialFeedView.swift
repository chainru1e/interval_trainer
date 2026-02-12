import SwiftUI

struct SocialFeedView: View {
    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            VStack(spacing: 24) {
                Spacer()

                // Offline placeholder
                VStack(spacing: 16) {
                    Image(systemName: "person.2.fill")
                        .font(.system(size: 48))
                        .foregroundColor(Theme.Colors.textTertiary)

                    Text("소셜 피드")
                        .font(Theme.Fonts.title())
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text("서버에 연결되면 팔로잉한 유저의\n운동 기록이 여기에 표시됩니다")
                        .font(Theme.Fonts.body(15))
                        .foregroundColor(Theme.Colors.textSecondary)
                        .multilineTextAlignment(.center)

                    // 오프라인 상태 배지
                    HStack(spacing: 6) {
                        Circle()
                            .fill(Theme.Colors.neonOrange)
                            .frame(width: 8, height: 8)
                        Text("오프라인 모드")
                            .font(Theme.Fonts.caption(12))
                            .foregroundColor(Theme.Colors.textTertiary)
                    }
                    .padding(.horizontal, 12)
                    .padding(.vertical, 6)
                    .background(
                        Capsule()
                            .fill(Theme.Colors.surfaceLight)
                    )
                }

                Spacer()
            }
            .padding(.horizontal)
        }
        .navigationTitle("소셜")
        .toolbarColorScheme(.dark, for: .navigationBar)
    }
}
