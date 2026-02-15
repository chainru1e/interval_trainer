import SwiftUI
import AuthenticationServices

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var animateGlow = false
    @State private var animateTitle = false

    var body: some View {
        ZStack {
            // Background
            Theme.Gradients.backgroundGradient
                .ignoresSafeArea()

            // Animated glow orbs
            backgroundOrbs

            ScrollView(showsIndicators: false) {
                VStack(spacing: Theme.Layout.isCompactHeight ? Theme.Layout.spacingL : Theme.Layout.spacingHuge) {
                    Spacer(minLength: Theme.Layout.isCompactHeight ? Theme.Layout.spacingM : Theme.Layout.spacingXXL)

                    // Logo & Title
                    VStack(spacing: Theme.Layout.isCompactHeight ? Theme.Layout.spacingS : Theme.Layout.spacingL) {
                        ZStack {
                            Circle()
                                .fill(Theme.Colors.neonOrange.opacity(0.15))
                                .frame(width: Theme.Layout.logoContainer, height: Theme.Layout.logoContainer)
                                .blur(radius: animateGlow ? 40 : 25)

                            Image("HIITLogo")
                                .resizable()
                                .aspectRatio(contentMode: .fit)
                                .frame(width: Theme.Layout.logoSize, height: Theme.Layout.logoSize)
                                .clipShape(RoundedRectangle(cornerRadius: 28))
                        }
                        .scaleEffect(animateGlow ? 1.05 : 1.0)

                        Text("HIIT")
                            .font(Theme.Fonts.hero(Theme.Layout.isCompactHeight ? Theme.FontSize.title : Theme.FontSize.hero))
                            .foregroundColor(Theme.Colors.textPrimary)
                            .shadow(color: Theme.Colors.neonOrange.opacity(0.5), radius: 20)

                        Text("고강도 인터벌 러닝 트레이너")
                            .font(Theme.Fonts.body())
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    .offset(y: animateTitle ? 0 : 20)
                    .opacity(animateTitle ? 1 : 0)

                    // Feature highlights
                    VStack(spacing: Theme.Layout.spacingM) {
                        featureRow(icon: "bolt.fill", text: "실시간 GPS 러닝 트래킹", color: Theme.Colors.neonCyan)
                        featureRow(icon: "chart.bar.fill", text: "상세 통계 & 개인 기록", color: Theme.Colors.neonGreen)
                        featureRow(icon: "applewatch", text: "Apple Watch 연동", color: Theme.Colors.neonPurple)
                    }
                    .padding(.horizontal, Theme.Layout.spacingHuge)
                    .offset(y: animateTitle ? 0 : 30)
                    .opacity(animateTitle ? 1 : 0)

                    Spacer(minLength: Theme.Layout.isCompactHeight ? Theme.Layout.spacingS : Theme.Layout.spacingXL)

                    // Login Buttons
                    VStack(spacing: Theme.Layout.spacingM) {
                    if authManager.isLoading {
                        ProgressView()
                            .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            .scaleEffect(1.2)
                            .frame(height: Theme.Layout.buttonHeightLarge)
                    } else {
                        // Apple Sign In Button
                        SignInWithAppleButton(.signIn) { request in
                            request.requestedScopes = [.fullName, .email]
                        } onCompletion: { _ in }
                            .signInWithAppleButtonStyle(.white)
                            .frame(height: Theme.Layout.buttonHeight)
                            .cornerRadius(Theme.Radius.xlarge)
                            .overlay(
                                RoundedRectangle(cornerRadius: Theme.Radius.xlarge)
                                    .stroke(Color.white.opacity(0.2), lineWidth: 1)
                            )
                            .onTapGesture {
                                authManager.signInWithApple()
                            }

                        // 카카오 로그인
                        socialLoginButton(
                            title: "카카오로 시작하기",
                            iconName: "message.fill",
                            bgColor: Color(red: 254/255, green: 229/255, blue: 0/255),
                            textColor: Color(red: 25/255, green: 25/255, blue: 25/255)
                        ) {
                            // TODO: 카카오 SDK 로그인 → accessToken 받은 후 호출
                            // authManager.signInWithSocialProvider(provider: "KAKAO", accessToken: token)
                        }

                        // 네이버 로그인
                        socialLoginButton(
                            title: "네이버로 시작하기",
                            iconName: "n.circle.fill",
                            bgColor: Color(red: 3/255, green: 199/255, blue: 90/255),
                            textColor: .white
                        ) {
                            // TODO: 네이버 SDK 로그인 → accessToken 받은 후 호출
                            // authManager.signInWithSocialProvider(provider: "NAVER", accessToken: token)
                        }

                        // 구글 로그인
                        socialLoginButton(
                            title: "Google로 시작하기",
                            iconName: "g.circle.fill",
                            bgColor: .white,
                            textColor: Color(red: 60/255, green: 60/255, blue: 60/255)
                        ) {
                            // TODO: Google SDK 로그인 → idToken 받은 후 호출
                            // authManager.signInWithSocialProvider(provider: "GOOGLE", accessToken: token)
                        }

                        // 구분선
                        HStack {
                            Rectangle().fill(Color.white.opacity(0.15)).frame(height: 1)
                            Text("또는")
                                .font(Theme.Fonts.caption())
                                .foregroundColor(Theme.Colors.textTertiary)
                            Rectangle().fill(Color.white.opacity(0.15)).frame(height: 1)
                        }
                        .padding(.vertical, Theme.Layout.scaled(4))

                        // 게스트 로그인 버튼
                        Button {
                            authManager.signInAsGuest()
                        } label: {
                            HStack(spacing: Theme.Layout.scaled(10)) {
                                Image(systemName: "person.fill")
                                    .font(.system(size: Theme.FontSize.subtitle))
                                Text("게스트로 시작하기")
                                    .font(Theme.Fonts.subtitle(Theme.FontSize.body))
                            }
                            .foregroundColor(Theme.Colors.textSecondary)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Layout.scaled(48))
                            .background(
                                RoundedRectangle(cornerRadius: Theme.Radius.xlarge)
                                    .fill(Color.white.opacity(0.08))
                                    .overlay(
                                        RoundedRectangle(cornerRadius: Theme.Radius.xlarge)
                                            .stroke(Color.white.opacity(0.12), lineWidth: 1)
                                    )
                            )
                        }
                    }

                    if let error = authManager.errorMessage {
                        Text(error)
                            .font(Theme.Fonts.caption())
                            .foregroundColor(Theme.Colors.error)
                            .multilineTextAlignment(.center)
                    }
                }
                .padding(.horizontal, Theme.Layout.paddingHLarge)
                .padding(.bottom, Theme.Layout.isCompactHeight ? Theme.Layout.spacingL : Theme.Layout.scaled(50))
                }
                .frame(minHeight: Theme.Layout.screenHeight - 100)
            }
        }
        .onAppear {
            withAnimation(Theme.Animation.slow) {
                animateTitle = true
            }
            withAnimation(.easeInOut(duration: 2).repeatForever(autoreverses: true)) {
                animateGlow = true
            }
        }
    }

    // MARK: - Sub Views
    private var backgroundOrbs: some View {
        ZStack {
            Circle()
                .fill(Theme.Colors.neonOrange.opacity(0.08))
                .frame(width: Theme.Layout.scaled(300), height: Theme.Layout.scaled(300))
                .blur(radius: 80)
                .offset(x: Theme.Layout.scaled(-80), y: Theme.Layout.scaled(-200))

            Circle()
                .fill(Theme.Colors.neonPurple.opacity(0.06))
                .frame(width: Theme.Layout.scaled(250), height: Theme.Layout.scaled(250))
                .blur(radius: 60)
                .offset(x: Theme.Layout.scaled(100), y: Theme.Layout.scaled(100))

            Circle()
                .fill(Theme.Colors.neonCyan.opacity(0.05))
                .frame(width: Theme.Layout.scaled(200), height: Theme.Layout.scaled(200))
                .blur(radius: 50)
                .offset(x: Theme.Layout.scaled(-60), y: Theme.Layout.scaled(300))
        }
    }

    private func socialLoginButton(title: String, iconName: String, bgColor: Color, textColor: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            HStack(spacing: Theme.Layout.scaled(10)) {
                Image(systemName: iconName)
                    .font(.system(size: Theme.FontSize.subtitle, weight: .semibold))
                Text(title)
                    .font(Theme.Fonts.subtitle(Theme.FontSize.body))
            }
            .foregroundColor(textColor)
            .frame(maxWidth: .infinity)
            .frame(height: Theme.Layout.buttonHeight)
            .background(
                RoundedRectangle(cornerRadius: Theme.Radius.xlarge)
                    .fill(bgColor)
            )
        }
    }

    private func featureRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: Theme.Layout.scaled(14)) {
            Image(systemName: icon)
                .font(.system(size: Theme.FontSize.subtitle))
                .foregroundColor(color)
                .frame(width: Theme.Layout.spacingXXL)

            Text(text)
                .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                .foregroundColor(Theme.Colors.textSecondary)

            Spacer()
        }
    }
}
