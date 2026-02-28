import SwiftUI

struct RunReadyView: View {
    @State private var showIntervalSetup = false
    @State private var intervalConfig = IntervalConfig.loadLast()
    @State private var animateContent = false
    @State private var showTips = false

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
            VStack(spacing: Theme.Layout.spacingXL) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: Theme.Layout.spacingXS) {
                        Text("인터벌 러닝")
                            .font(Theme.Fonts.title(Theme.FontSize.titleLarge))
                            .foregroundColor(Theme.Colors.textPrimary)
                        Text("고강도 인터벌로 실력을 키워보세요")
                            .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, Theme.Layout.spacingXL)
                .padding(.top, Theme.Layout.paddingH)

                // Last Config Summary Card
                lastConfigCard
                    .padding(.horizontal, Theme.Layout.paddingH)
                    .offset(y: animateContent ? 0 : 30)
                    .opacity(animateContent ? 1 : 0)

                // Quick Start Button — large CTA
                Button {
                    withAnimation(Theme.Animation.springy) {
                        showIntervalSetup = true
                    }
                } label: {
                    HStack(spacing: Theme.Layout.spacingM) {
                        Image(systemName: "bolt.fill")
                            .font(.system(size: Theme.FontSize.title, weight: .bold))

                        Text("인터벌 시작하기")
                            .font(Theme.Fonts.subtitle(Theme.FontSize.metricSmall))
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 64)
                    .background(Theme.Gradients.fireGradient)
                    .cornerRadius(Theme.Radius.xlarge)
                    .shadow(color: Theme.Colors.neonOrange.opacity(0.5), radius: 20, y: 4)
                }
                .buttonStyle(.plain)
                .padding(.horizontal, Theme.Layout.paddingH)
                .offset(y: animateContent ? 0 : 40)
                .opacity(animateContent ? 1 : 0)

                // Tips Section
                tipsSection
                    .padding(.horizontal, Theme.Layout.paddingH)
                    .offset(y: animateContent ? 0 : 50)
                    .opacity(animateContent ? 1 : 0)

                Spacer(minLength: Theme.Layout.spacingHuge)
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
        VStack(alignment: .leading, spacing: Theme.Layout.spacingL) {
            // Top Row
            HStack(alignment: .top) {
                VStack(alignment: .leading, spacing: Theme.Layout.spacingIconText) {
                    HStack(spacing: Theme.Layout.spacingS) {
                        Image(systemName: "flame.fill")
                            .font(.system(size: Theme.FontSize.metricSmall))
                            .foregroundColor(Theme.Colors.neonOrange)

                        Text("마지막 설정")
                            .font(Theme.Fonts.subtitle(Theme.FontSize.body))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }

                    Text("\(intervalConfig.totalSets)세트 × \(intervalConfig.sprintDistance)m")
                        .font(Theme.Fonts.title(Theme.FontSize.title))
                        .foregroundColor(Theme.Colors.textPrimary)
                }

                Spacer()

                // Fire icon glow
                ZStack {
                    Circle()
                        .fill(Theme.Colors.neonOrange.opacity(0.15))
                        .frame(width: Theme.Layout.buttonHeightLarge, height: Theme.Layout.buttonHeightLarge)
                        .blur(radius: 8)

                    Image(systemName: "bolt.fill")
                        .font(.system(size: Theme.FontSize.title, weight: .bold))
                        .foregroundStyle(Theme.Gradients.fireGradient)
                }
            }

            // Pace Info
            HStack(spacing: Theme.Layout.spacingXL) {
                HStack(spacing: Theme.Layout.spacingIconText) {
                    Circle()
                        .fill(Theme.Colors.neonRed)
                        .frame(width: Theme.Layout.spacingS, height: Theme.Layout.spacingS)
                    Text("질주 \(intervalConfig.sprintPaceString)")
                        .font(Theme.Fonts.metricSmall(Theme.FontSize.captionLarge))
                        .foregroundColor(Theme.Colors.neonRed)
                }

                HStack(spacing: Theme.Layout.spacingIconText) {
                    Circle()
                        .fill(Theme.Colors.neonCyan)
                        .frame(width: Theme.Layout.spacingS, height: Theme.Layout.spacingS)
                    Text("회복 \(intervalConfig.recoveryPaceString)")
                        .font(Theme.Fonts.metricSmall(Theme.FontSize.captionLarge))
                        .foregroundColor(Theme.Colors.neonCyan)
                }

                Spacer()
            }

            // Bottom: Estimated Distance
            Text("예상 총 거리 \(String(format: "%.1f", Double(intervalConfig.estimatedTotalDistance) / 1000))km")
                .font(Theme.Fonts.caption(Theme.FontSize.captionSmall))
                .foregroundColor(Theme.Colors.textTertiary)
        }
        .padding(Theme.Layout.paddingH)
        .glassBackground()
    }

    // MARK: - Tips Section

    private var tipsSection: some View {
        VStack(alignment: .leading, spacing: Theme.Layout.spacingM) {
            Button {
                withAnimation(Theme.Animation.smooth) {
                    showTips.toggle()
                }
            } label: {
                HStack {
                    Text("인터벌 트레이닝 팁")
                        .font(Theme.Fonts.subtitle())
                        .foregroundColor(Theme.Colors.textPrimary)
                    Spacer()
                    Image(systemName: showTips ? "chevron.up" : "chevron.down")
                        .font(.system(size: Theme.FontSize.captionLarge, weight: .semibold))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }
            .buttonStyle(.plain)

            if showTips {
                VStack(spacing: Theme.Layout.spacingS) {
                    tipRow(icon: "heart.fill", text: "충분한 워밍업 후 시작하세요", color: Theme.Colors.neonOrange)
                    tipRow(icon: "wind", text: "회복 구간에서는 완전히 멈추지 마세요", color: Theme.Colors.neonCyan)
                    tipRow(icon: "chart.line.uptrend.xyaxis", text: "점진적으로 세트 수를 늘려보세요", color: Theme.Colors.neonOrange)
                    tipRow(icon: "moon.fill", text: "충분한 휴식으로 회복하세요", color: Theme.Colors.neonCyan)
                }
                .padding(Theme.Layout.spacingL)
                .glassBackground()
                .transition(.opacity.combined(with: .move(edge: .top)))
            }
        }
    }

    private func tipRow(icon: String, text: String, color: Color) -> some View {
        HStack(spacing: Theme.Layout.spacingM) {
            Image(systemName: icon)
                .font(.system(size: Theme.FontSize.captionLarge))
                .foregroundColor(color)
                .frame(width: Theme.Layout.spacingXL)

            Text(text)
                .font(Theme.Fonts.body(Theme.FontSize.captionLarge))
                .foregroundColor(Theme.Colors.textSecondary)

            Spacer()
        }
    }
}
