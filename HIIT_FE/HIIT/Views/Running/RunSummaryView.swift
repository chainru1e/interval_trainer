import SwiftUI

struct RunSummaryView: View {
    let distance: Double
    let duration: TimeInterval
    let pace: Double
    let heartRate: Int
    let calories: Double
    let workoutType: String
    let laps: [LapRecord]
    let onDismiss: () -> Void

    @EnvironmentObject var localStore: LocalStore
    @State private var isSaving = false
    @State private var saveMessage: String?
    @State private var animateIn = false
    @State private var isSaved = false

    init(
        distance: Double,
        duration: TimeInterval,
        pace: Double,
        heartRate: Int = 0,
        calories: Double = 0,
        workoutType: String = "BASIC",
        laps: [LapRecord] = [],
        onDismiss: @escaping () -> Void
    ) {
        self.distance = distance
        self.duration = duration
        self.pace = pace
        self.heartRate = heartRate
        self.calories = calories
        self.workoutType = workoutType
        self.laps = laps
        self.onDismiss = onDismiss
    }

    var body: some View {
        ZStack {
            Theme.Gradients.backgroundGradient.ignoresSafeArea()

            ScrollView(showsIndicators: false) {
                VStack(spacing: Theme.Layout.spacingXL) {
                    // Header
                    VStack(spacing: Theme.Layout.spacingS) {
                        Image(systemName: isIntervalWorkout ? "flame.fill" : "checkmark.circle.fill")
                            .font(.system(size: Theme.FontSize.heroLarge))
                            .foregroundStyle(isIntervalWorkout ? Theme.Gradients.fireGradient : Theme.Gradients.cyanGlow)
                            .scaleEffect(animateIn ? 1 : 0.5)
                            .opacity(animateIn ? 1 : 0)

                        Text(isIntervalWorkout ? "인터벌 완료!" : "러닝 완료!")
                            .font(Theme.Fonts.title(Theme.FontSize.titleLarge))
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    .padding(.top, Theme.Layout.spacingHuge)

                    // Metrics
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: Theme.Layout.spacingL) {
                        summaryMetric(label: "거리", value: String(format: "%.2f", distance / 1000), unit: "km")
                        summaryMetric(label: "시간", value: formatDuration(duration), unit: "")
                        summaryMetric(label: "페이스", value: formatPace(pace), unit: "/km")
                    }
                    .padding(.horizontal)

                    // Extra metrics row
                    if heartRate > 0 || calories > 0 {
                        HStack(spacing: Theme.Layout.spacingM) {
                            if heartRate > 0 {
                                summaryMetric(label: "심박수", value: "\(heartRate)", unit: "bpm")
                            }
                            if calories > 0 {
                                summaryMetric(label: "칼로리", value: String(format: "%.0f", calories), unit: "kcal")
                            }
                        }
                        .padding(.horizontal)
                    }

                    // Map placeholder
                    RoundedRectangle(cornerRadius: Theme.Radius.large)
                        .fill(Theme.Colors.cardBackground)
                        .frame(height: Theme.Layout.mapHeight)
                        .overlay(
                            VStack(spacing: Theme.Layout.spacingS) {
                                Image(systemName: "map")
                                    .font(.system(size: Theme.FontSize.metric))
                                    .foregroundColor(Theme.Colors.textTertiary)
                                Text("경로 지도")
                                    .font(Theme.Fonts.caption())
                                    .foregroundColor(Theme.Colors.textTertiary)
                            }
                        )
                        .padding(.horizontal)

                    // Interval Lap Details
                    if isIntervalWorkout && !laps.isEmpty {
                        intervalDetailSection
                    }

                    // Save status
                    if let message = saveMessage {
                        HStack(spacing: Theme.Layout.spacingIconText) {
                            Image(systemName: isSaved ? "checkmark.circle.fill" : "info.circle")
                                .foregroundColor(isSaved ? Theme.Colors.neonGreen : Theme.Colors.neonOrange)
                            Text(message)
                                .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                                .foregroundColor(isSaved ? Theme.Colors.neonGreen : Theme.Colors.neonOrange)
                        }
                    }

                    // Buttons
                    VStack(spacing: Theme.Layout.spacingM) {
                        Button {
                            saveWorkout()
                        } label: {
                            HStack {
                                if isSaving {
                                    ProgressView()
                                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                                } else {
                                    Image(systemName: isSaved ? "checkmark" : "square.and.arrow.down")
                                    Text(isSaved ? "저장 완료" : "저장하기")
                                }
                            }
                            .font(Theme.Fonts.subtitle(Theme.FontSize.body))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: Theme.Layout.buttonHeight)
                            .background {
                                if isSaved {
                                    Theme.Colors.neonGreen.opacity(0.6)
                                } else {
                                    Theme.Gradients.cyanGlow
                                }
                            }
                            .cornerRadius(Theme.Radius.xlarge)
                        }
                        .disabled(isSaving || isSaved)

                        Button {
                            onDismiss()
                        } label: {
                            Text(isSaved ? "닫기" : "삭제하고 나가기")
                                .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    .padding(.horizontal, Theme.Layout.paddingHLarge)
                    .padding(.bottom, Theme.Layout.spacingHuge)
                }
            }
        }
        .onAppear {
            withAnimation(Theme.Animation.springy.delay(0.2)) {
                animateIn = true
            }
        }
    }

    private func summaryMetric(label: String, value: String, unit: String) -> some View {
        VStack(spacing: Theme.Layout.spacingIconText) {
            Text(label)
                .font(Theme.Fonts.caption(Theme.FontSize.caption))
                .foregroundColor(Theme.Colors.textSecondary)

            Text(value)
                .font(Theme.Fonts.metric(Theme.FontSize.titleLarge))
                .foregroundColor(Theme.Colors.textPrimary)

            if !unit.isEmpty {
                Text(unit)
                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Layout.spacingL)
        .glassBackground()
    }

    private func formatDuration(_ interval: TimeInterval) -> String {
        let minutes = Int(interval) / 60
        let seconds = Int(interval) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func formatPace(_ pace: Double) -> String {
        guard pace > 0 else { return "-'--\"" }
        let min = Int(pace)
        let sec = Int((pace - Double(min)) * 60)
        return String(format: "%d'%02d\"", min, sec)
    }

    // MARK: - Interval Helpers

    private var isIntervalWorkout: Bool {
        workoutType == "INTERVAL_TRACK" || workoutType == "INTERVAL"
    }

    private var sprintLaps: [LapRecord] {
        laps.filter { $0.lapType == "SPRINT" }
    }

    private var recoveryLaps: [LapRecord] {
        laps.filter { $0.lapType == "RECOVERY" }
    }

    private var avgSprintPace: Double {
        let paces = sprintLaps.map(\.averagePace).filter { $0 > 0 }
        guard !paces.isEmpty else { return 0 }
        return paces.reduce(0, +) / Double(paces.count)
    }

    private var avgRecoveryPace: Double {
        let paces = recoveryLaps.map(\.averagePace).filter { $0 > 0 }
        guard !paces.isEmpty else { return 0 }
        return paces.reduce(0, +) / Double(paces.count)
    }

    // MARK: - Interval Detail Section

    private var intervalDetailSection: some View {
        VStack(spacing: Theme.Layout.spacingL) {
            // Section Header
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(Theme.Colors.neonOrange)
                Text("인터벌 상세")
                    .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
                Text("\(sprintLaps.count)세트")
                    .font(Theme.Fonts.caption(Theme.FontSize.captionLarge))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            // Average Pace Summary
            HStack(spacing: Theme.Layout.spacingM) {
                // Sprint avg
                VStack(spacing: Theme.Layout.spacingIconText) {
                    HStack(spacing: Theme.Layout.spacingXS) {
                        Circle()
                            .fill(Theme.Colors.neonRed)
                            .frame(width: Theme.Layout.spacingS, height: Theme.Layout.spacingS)
                        Text("평균 질주")
                            .font(Theme.Fonts.caption(Theme.FontSize.caption))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Text(formatPace(avgSprintPace))
                        .font(Theme.Fonts.metric(Theme.FontSize.title))
                        .foregroundColor(Theme.Colors.neonRed)
                    Text("/km")
                        .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Layout.spacingCardInner)
                .glassBackground()
                .neonBorder(Theme.Colors.neonRed)

                // Recovery avg
                VStack(spacing: Theme.Layout.spacingIconText) {
                    HStack(spacing: Theme.Layout.spacingXS) {
                        Circle()
                            .fill(Theme.Colors.neonCyan)
                            .frame(width: Theme.Layout.spacingS, height: Theme.Layout.spacingS)
                        Text("평균 회복")
                            .font(Theme.Fonts.caption(Theme.FontSize.caption))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Text(formatPace(avgRecoveryPace))
                        .font(Theme.Fonts.metric(Theme.FontSize.title))
                        .foregroundColor(Theme.Colors.neonCyan)
                    Text("/km")
                        .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, Theme.Layout.spacingCardInner)
                .glassBackground()
                .neonBorder(Theme.Colors.neonCyan)
            }

            // Lap Cards
            ForEach(laps) { lap in
                lapCard(lap: lap)
            }
        }
        .padding(.horizontal)
    }

    private func lapCard(lap: LapRecord) -> some View {
        let isSprint = lap.lapType == "SPRINT"
        let color = isSprint ? Theme.Colors.neonRed : Theme.Colors.neonCyan
        let phaseLabel = isSprint ? "질주" : "회복"
        let phaseEmoji = isSprint ? "🔥" : "❄️"

        return HStack(spacing: Theme.Layout.spacingM) {
            // Phase indicator
            VStack(spacing: Theme.Layout.spacingXXS) {
                Text(phaseEmoji)
                    .font(.system(size: Theme.FontSize.captionLarge))
                Text("#\(lap.number)")
                    .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                    .foregroundColor(color)
            }
            .frame(width: Theme.Layout.avatarSmall)

            // Details
            VStack(alignment: .leading, spacing: Theme.Layout.spacingXS) {
                Text(phaseLabel)
                    .font(Theme.Fonts.body(Theme.FontSize.captionLarge))
                    .foregroundColor(color)

                HStack(spacing: Theme.Layout.spacingL) {
                    Label(String(format: "%.0fm", lap.distance), systemImage: "ruler")
                        .font(Theme.Fonts.caption(Theme.FontSize.caption))
                        .foregroundColor(Theme.Colors.textSecondary)

                    Label(formatLapDuration(lap.duration), systemImage: "clock")
                        .font(Theme.Fonts.caption(Theme.FontSize.caption))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }

            Spacer()

            // Pace
            VStack(alignment: .trailing, spacing: Theme.Layout.spacingXXS) {
                Text(formatPace(lap.averagePace))
                    .font(Theme.Fonts.metricSmall(Theme.FontSize.subtitle))
                    .foregroundColor(Theme.Colors.textPrimary)
                Text("/km")
                    .font(Theme.Fonts.caption(Theme.Layout.scaled(10)))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .padding(Theme.Layout.spacingM)
        .glassBackground()
        .neonBorder(color)
    }

    private func formatLapDuration(_ seconds: Double) -> String {
        let min = Int(seconds) / 60
        let sec = Int(seconds) % 60
        return String(format: "%d:%02d", min, sec)
    }

    private func saveWorkout() {
        isSaving = true

        let now = Date()
        let startDate = now.addingTimeInterval(-duration)

        localStore.saveWorkout(
            workoutType: workoutType,
            startDate: startDate,
            endDate: now,
            totalDistance: distance,
            totalDuration: duration,
            averagePace: pace,
            averageHeartRate: heartRate,
            totalCalories: calories,
            device: "IPHONE",
            laps: laps
        )

        // 목표 진행도 업데이트
        localStore.updateGoalProgress()

        isSaved = true
        saveMessage = "로컬에 저장 완료!"
        isSaving = false
    }
}
