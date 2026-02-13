import SwiftUI

struct RunReadyView: View {
    @State private var showIntervalSetup = false
    @State private var intervalConfig = IntervalConfig.loadLast()
    @State private var animateContent = false

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            if showIntervalSetup {
                IntervalSetupView(
                    config: $intervalConfig,
                    isPresented: $showIntervalSetup
                )
            } else {
                intervalReadyContent
            }
        }
        .navigationBarHidden(true)
    }

    // MARK: - Interval Ready Content

    private var intervalReadyContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 24) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("인터벌 러닝")
                            .font(Theme.Fonts.title(28))
                            .foregroundColor(Theme.Colors.textPrimary)
                        Text("고강도 인터벌로 실력을 키워보세요")
                            .font(Theme.Fonts.body(15))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                // Last Config Summary Card
                lastConfigCard
                    .padding(.horizontal, 20)
                    .offset(y: animateContent ? 0 : 30)
                    .opacity(animateContent ? 1 : 0)

                // Quick Start Button
                Button {
                    withAnimation(Theme.Animation.springy) {
                        showIntervalSetup = true
                    }
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: 20, weight: .bold))
                            .foregroundStyle(Theme.Gradients.fireGradient)

                        Text("인터벌 설정")
                            .font(Theme.Fonts.subtitle(18))
                            .foregroundColor(Theme.Colors.textPrimary)

                        Spacer()

                        Image(systemName: "chevron.right")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(Theme.Colors.neonOrange)
                    }
                    .padding(20)
                    .glassBackground()
                    .neonBorder(Theme.Colors.neonOrange)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 20)
                .offset(y: animateContent ? 0 : 40)
                .opacity(animateContent ? 1 : 0)

                // Tips Section
                tipsSection
                    .padding(.horizontal, 20)
                    .offset(y: animateContent ? 0 : 50)
                    .opacity(animateContent ? 1 : 0)

                Spacer(minLength: 40)
            }
        }
        .onAppear {
            intervalConfig = IntervalConfig.loadLast()
            withAnimation(Theme.Animation.springy.delay(0.1)) {
                animateContent = true
            }
        }
        .onDisappear {
            animateContent = false
        }
    }

    // MARK: - Last Config Card

    private var lastConfigCard: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Top Row
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: 6) {
                    HStack(spacing: 8) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: 22))
                            .foregroundColor(Theme.Colors.neonOrange)

                        Text("마지막 설정")
                            .font(Theme.Fonts.subtitle(16))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }

                    Text("\(intervalConfig.totalSets)세트 × \(intervalConfig.sprintDistance)m")
                        .font(Theme.Fonts.title(24))
                        .foregroundColor(Theme.Colors.textPrimary)
                }

                Spacer()

                // Fire icon glow
                ZStack {
                    Circle()
                        .fill(Theme.Colors.neonOrange.opacity(0.15))
                        .frame(width: 56, height: 56)
                        .blur(radius: 8)

                    Image(systemName: "bolt.fill")
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(Theme.Gradients.fireGradient)
                }
            }

            // Pace Info
            HStack(spacing: 24) {
                HStack(spacing: 6) {
                    Circle()
                        .fill(Theme.Colors.neonRed)
                        .frame(width: 8, height: 8)
                    Text("질주 \(intervalConfig.sprintPaceString)")
                        .font(Theme.Fonts.metricSmall(14))
                        .foregroundColor(Theme.Colors.neonRed)
                }

                HStack(spacing: 6) {
                    Circle()
                        .fill(Theme.Colors.neonCyan)
                        .frame(width: 8, height: 8)
                    Text("회복 \(intervalConfig.recoveryPaceString)")
                        .font(Theme.Fonts.metricSmall(14))
                        .foregroundColor(Theme.Colors.neonCyan)
                }

                Spacer()
            }

            // Bottom: Estimated Distance
            Text("예상 총 거리 \(String(format: "%.1f", Double(intervalConfig.estimatedTotalDistance) / 1000))km")
                .font(Theme.Fonts.caption(13))
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .padding(20)
        .glassBackground()
    }

    // MARK: - Tips Section

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("인터벌 트레이닝 팁")
                .font(Theme.Fonts.subtitle())
                .foregroundColor(Theme.Colors.textPrimary)

            VStack(spacing: 8) {
                tipRow(icon: "heart.fill", text: "충분한 워밍업 후 시작하세요", color: Theme.Colors.neonRed)
                tipRow(icon: "wind", text: "회복 구간에서는 완전히 멈추지 마세요", color: Theme.Colors.neonCyan)
                tipRow(icon: "chart.line.uptrend.xyaxis", text: "점진적으로 세트 수를 늘려보세요", color: Theme.Colors.neonGreen)
                tipRow(icon: "moon.fill", text: "충분한 휴식으로 회복하세요", color: Theme.Colors.neonPurple)
            }
            .padding(16)
            .glassBackground()
        }
    }

    private func tipRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .font(.system(size: 14))
                .foregroundColor(color)
                .frame(width: 24)

            Text(text)
                .font(Theme.Fonts.body(14))
                .foregroundColor(Theme.Colors.textSecondary)

            Spacer()
        }
    }
}
