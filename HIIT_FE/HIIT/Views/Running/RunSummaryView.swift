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
                VStack(spacing: 24) {
                    // Header
                    VStack(spacing: 8) {
                        Image(systemName: isIntervalWorkout ? "flame.fill" : "checkmark.circle.fill")
                            .font(.system(size: 56))
                            .foregroundStyle(isIntervalWorkout ? Theme.Gradients.fireGradient : Theme.Gradients.cyanGlow)
                            .scaleEffect(animateIn ? 1 : 0.5)
                            .opacity(animateIn ? 1 : 0)

                        Text(isIntervalWorkout ? "인터벌 완료!" : "러닝 완료!")
                            .font(Theme.Fonts.title(28))
                            .foregroundColor(Theme.Colors.textPrimary)
                    }
                    .padding(.top, 40)

                    // Metrics
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        summaryMetric(label: "거리", value: String(format: "%.2f", distance / 1000), unit: "km")
                        summaryMetric(label: "시간", value: formatDuration(duration), unit: "")
                        summaryMetric(label: "페이스", value: formatPace(pace), unit: "/km")
                    }
                    .padding(.horizontal)

                    // Extra metrics row
                    if heartRate > 0 || calories > 0 {
                        HStack(spacing: 12) {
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
                        .frame(height: 200)
                        .overlay(
                            VStack(spacing: 8) {
                                Image(systemName: "map")
                                    .font(.system(size: 32))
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
                        HStack(spacing: 6) {
                            Image(systemName: isSaved ? "checkmark.circle.fill" : "info.circle")
                                .foregroundColor(isSaved ? Theme.Colors.neonGreen : Theme.Colors.neonOrange)
                            Text(message)
                                .font(Theme.Fonts.caption(14))
                                .foregroundColor(isSaved ? Theme.Colors.neonGreen : Theme.Colors.neonOrange)
                        }
                    }

                    // Buttons
                    VStack(spacing: 12) {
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
                            .font(Theme.Fonts.subtitle(16))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .frame(height: 52)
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
                                .font(Theme.Fonts.body(15))
                                .foregroundColor(Theme.Colors.textSecondary)
                        }
                    }
                    .padding(.horizontal, 32)
                    .padding(.bottom, 40)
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
        VStack(spacing: 6) {
            Text(label)
                .font(Theme.Fonts.caption(12))
                .foregroundColor(Theme.Colors.textSecondary)

            Text(value)
                .font(Theme.Fonts.metric(28))
                .foregroundColor(Theme.Colors.textPrimary)

            if !unit.isEmpty {
                Text(unit)
                    .font(Theme.Fonts.caption(11))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 16)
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
        VStack(spacing: 16) {
            // Section Header
            HStack {
                Image(systemName: "flame.fill")
                    .foregroundColor(Theme.Colors.neonOrange)
                Text("인터벌 상세")
                    .font(Theme.Fonts.subtitle(18))
                    .foregroundColor(Theme.Colors.textPrimary)
                Spacer()
                Text("\(sprintLaps.count)세트")
                    .font(Theme.Fonts.caption(14))
                    .foregroundColor(Theme.Colors.textSecondary)
            }

            // Average Pace Summary
            HStack(spacing: 12) {
                // Sprint avg
                VStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Theme.Colors.neonRed)
                            .frame(width: 8, height: 8)
                        Text("평균 질주")
                            .font(Theme.Fonts.caption(12))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Text(formatPace(avgSprintPace))
                        .font(Theme.Fonts.metric(24))
                        .foregroundColor(Theme.Colors.neonRed)
                    Text("/km")
                        .font(Theme.Fonts.caption(11))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .glassBackground()
                .neonBorder(Theme.Colors.neonRed)

                // Recovery avg
                VStack(spacing: 6) {
                    HStack(spacing: 4) {
                        Circle()
                            .fill(Theme.Colors.neonCyan)
                            .frame(width: 8, height: 8)
                        Text("평균 회복")
                            .font(Theme.Fonts.caption(12))
                            .foregroundColor(Theme.Colors.textSecondary)
                    }
                    Text(formatPace(avgRecoveryPace))
                        .font(Theme.Fonts.metric(24))
                        .foregroundColor(Theme.Colors.neonCyan)
                    Text("/km")
                        .font(Theme.Fonts.caption(11))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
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

        return HStack(spacing: 12) {
            // Phase indicator
            VStack(spacing: 2) {
                Text(phaseEmoji)
                    .font(.system(size: 14))
                Text("#\(lap.number)")
                    .font(Theme.Fonts.caption(11))
                    .foregroundColor(color)
            }
            .frame(width: 36)

            // Details
            VStack(alignment: .leading, spacing: 4) {
                Text(phaseLabel)
                    .font(Theme.Fonts.body(14))
                    .foregroundColor(color)

                HStack(spacing: 16) {
                    Label(String(format: "%.0fm", lap.distance), systemImage: "ruler")
                        .font(Theme.Fonts.caption(12))
                        .foregroundColor(Theme.Colors.textSecondary)

                    Label(formatLapDuration(lap.duration), systemImage: "clock")
                        .font(Theme.Fonts.caption(12))
                        .foregroundColor(Theme.Colors.textSecondary)
                }
            }

            Spacer()

            // Pace
            VStack(alignment: .trailing, spacing: 2) {
                Text(formatPace(lap.averagePace))
                    .font(Theme.Fonts.metricSmall(18))
                    .foregroundColor(Theme.Colors.textPrimary)
                Text("/km")
                    .font(Theme.Fonts.caption(10))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .padding(12)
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
