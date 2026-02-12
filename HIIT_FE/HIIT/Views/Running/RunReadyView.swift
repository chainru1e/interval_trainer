import SwiftUI

struct RunReadyView: View {
    @State private var selectedWorkout: WorkoutSelection?
    @State private var intervalConfig = IntervalConfig.loadLast()
    @State private var animateCards = false

    enum WorkoutSelection: Identifiable {
        case interval
        case outdoor
        case track
        case treadmill

        var id: String {
            switch self {
            case .interval: return "interval"
            case .outdoor: return "outdoor"
            case .track: return "track"
            case .treadmill: return "treadmill"
            }
        }
    }

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            switch selectedWorkout {
            case .interval:
                IntervalSetupView(
                    config: $intervalConfig,
                    isPresented: Binding(
                        get: { selectedWorkout == .interval },
                        set: { if !$0 { selectedWorkout = nil } }
                    )
                )
            case .outdoor:
                LiveRunView(
                    isPresented: Binding(
                        get: { selectedWorkout != nil },
                        set: { if !$0 { selectedWorkout = nil } }
                    ),
                    workoutType: "BASIC"
                )
            case .track:
                LiveRunView(
                    isPresented: Binding(
                        get: { selectedWorkout != nil },
                        set: { if !$0 { selectedWorkout = nil } }
                    ),
                    workoutType: "TRACK"
                )
            case .treadmill:
                LiveRunView(
                    isPresented: Binding(
                        get: { selectedWorkout != nil },
                        set: { if !$0 { selectedWorkout = nil } }
                    ),
                    workoutType: "TREADMILL"
                )
            case nil:
                workoutSelectionContent
            }
        }
        .navigationBarHidden(true)
    }

    // MARK: - Workout Selection Cards

    private var workoutSelectionContent: some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 16) {
                // Header
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("워크아웃")
                            .font(Theme.Fonts.title(28))
                            .foregroundColor(Theme.Colors.textPrimary)
                        Text("오늘의 러닝을 선택하세요")
                            .font(Theme.Fonts.body(15))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Spacer()
                }
                .padding(.horizontal, 24)
                .padding(.top, 20)

                // Main: Interval Card (Hero)
                intervalHeroCard
                    .padding(.horizontal, 20)
                    .offset(y: animateCards ? 0 : 30)
                    .opacity(animateCards ? 1 : 0)

                // Sub Cards
                VStack(spacing: 12) {
                    workoutCard(
                        icon: "figure.run",
                        title: "야외 러닝",
                        subtitle: "GPS로 러닝을 기록합니다",
                        color: Theme.Colors.neonCyan,
                        gradient: Theme.Gradients.cyanGlow
                    ) {
                        withAnimation(Theme.Animation.springy) {
                            selectedWorkout = .outdoor
                        }
                    }
                    .offset(y: animateCards ? 0 : 40)
                    .opacity(animateCards ? 1 : 0)

                    workoutCard(
                        icon: "circle.circle",
                        title: "트랙 러닝",
                        subtitle: "400m 트랙에서 러닝을 기록합니다",
                        color: Theme.Colors.neonPurple,
                        gradient: Theme.Gradients.purpleGlow
                    ) {
                        withAnimation(Theme.Animation.springy) {
                            selectedWorkout = .track
                        }
                    }
                    .offset(y: animateCards ? 0 : 50)
                    .opacity(animateCards ? 1 : 0)

                    workoutCard(
                        icon: "figure.run.treadmill",
                        title: "트레드밀",
                        subtitle: "실내 러닝을 기록합니다",
                        color: Theme.Colors.neonGreen,
                        gradient: Theme.Gradients.greenGlow
                    ) {
                        withAnimation(Theme.Animation.springy) {
                            selectedWorkout = .treadmill
                        }
                    }
                    .offset(y: animateCards ? 0 : 60)
                    .opacity(animateCards ? 1 : 0)
                }
                .padding(.horizontal, 20)
                .padding(.bottom, 40)
            }
        }
        .onAppear {
            intervalConfig = IntervalConfig.loadLast()
            withAnimation(Theme.Animation.springy.delay(0.1)) {
                animateCards = true
            }
        }
        .onDisappear {
            animateCards = false
        }
    }

    // MARK: - Interval Hero Card

    private var intervalHeroCard: some View {
        Button {
            withAnimation(Theme.Animation.springy) {
                selectedWorkout = .interval
            }
        } label: {
            VStack(alignment: .leading, spacing: 16) {
                // Top Row
                HStack(alignment: .top) {
                    VStack(alignment: .leading, spacing: 6) {
                        HStack(spacing: 8) {
                            Image(systemName: "flame.fill")
                                .font(.system(size: 22))
                                .foregroundColor(Theme.Colors.neonOrange)

                            Text("인터벌")
                                .font(Theme.Fonts.title(24))
                                .foregroundColor(Theme.Colors.textPrimary)
                        }

                        Text("\(intervalConfig.totalSets)세트 × \(intervalConfig.sprintDistance)m")
                            .font(Theme.Fonts.subtitle(16))
                            .foregroundColor(Theme.Colors.textSecondary)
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
                HStack {
                    Text("예상 \(String(format: "%.1f", Double(intervalConfig.estimatedTotalDistance) / 1000))km")
                        .font(Theme.Fonts.caption(13))
                        .foregroundColor(Theme.Colors.textTertiary)

                    Spacer()

                    HStack(spacing: 4) {
                        Text("설정")
                            .font(Theme.Fonts.caption(13))
                            .foregroundColor(Theme.Colors.neonOrange)
                        Image(systemName: "chevron.right")
                            .font(.system(size: 11, weight: .semibold))
                            .foregroundColor(Theme.Colors.neonOrange)
                    }
                }
            }
            .padding(20)
            .glassBackground()
            .neonBorder(Theme.Colors.neonOrange)
        }
        .buttonStyle(.plain)
    }

    // MARK: - Sub Workout Card

    private func workoutCard(
        icon: String,
        title: String,
        subtitle: String,
        color: Color,
        gradient: LinearGradient,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Icon
                ZStack {
                    Circle()
                        .fill(color.opacity(0.12))
                        .frame(width: 48, height: 48)

                    Image(systemName: icon)
                        .font(.system(size: 20, weight: .semibold))
                        .foregroundStyle(gradient)
                }

                // Text
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(Theme.Fonts.subtitle(17))
                        .foregroundColor(Theme.Colors.textPrimary)

                    Text(subtitle)
                        .font(Theme.Fonts.caption(13))
                        .foregroundColor(Theme.Colors.textTertiary)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
            .padding(16)
            .glassBackground()
        }
        .buttonStyle(.plain)
    }
}
