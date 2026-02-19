import SwiftUI

struct LiveRunView: View {
    @Binding var isPresented: Bool
    var workoutType: String = "BASIC"

    @StateObject private var workoutManager = iPhoneWorkoutManager()
    private let voiceManager = VoiceFeedbackManager.shared
    @State private var isPaused = false
    @State private var showSummary = false
    @State private var milestoneTimer: Timer?

    var body: some View {
        ZStack {
            Theme.Colors.background.ignoresSafeArea()

            if showSummary {
                RunSummaryView(
                    distance: workoutManager.totalDistance,
                    duration: workoutManager.elapsedTime,
                    pace: workoutManager.averagePace,
                    calories: workoutManager.totalCalories,
                    workoutType: workoutType,
                    onDismiss: {
                        isPresented = false
                    }
                )
            } else {
                runningContent
            }
        }
        .onAppear {
            workoutManager.startTracking()
            voiceManager.announceWorkoutStart()
            // 5초마다 거리 마일스톤 체크
            milestoneTimer = Timer.scheduledTimer(withTimeInterval: 5, repeats: true) { _ in
                Task { @MainActor in
                    voiceManager.checkDistanceMilestone(
                        totalDistance: workoutManager.totalDistance,
                        elapsedTime: workoutManager.elapsedTime,
                        averagePace: workoutManager.averagePace
                    )
                }
            }
        }
        .onDisappear {
            workoutManager.stopTracking()
            milestoneTimer?.invalidate()
            milestoneTimer = nil
        }
    }

    private var runningContent: some View {
        VStack(spacing: 0) {
            // Timer
            Text(formatTime(workoutManager.elapsedTime))
                .font(Theme.Fonts.hero(Theme.FontSize.heroLarge))
                .foregroundColor(Theme.Colors.textPrimary)
                .monospacedDigit()
                .shadow(color: Theme.Colors.neonCyan.opacity(0.3), radius: 12)
                .padding(.top, Theme.Layout.startButtonHeight)

            Spacer()

            // Metrics Grid
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: Theme.Layout.paddingH) {
                metricBox(
                    label: "거리",
                    value: String(format: "%.2f", workoutManager.totalDistance / 1000),
                    unit: "km",
                    color: Theme.Colors.neonCyan
                )
                metricBox(
                    label: "페이스",
                    value: formatPace(workoutManager.currentPace),
                    unit: "/km",
                    color: Theme.Colors.neonGreen
                )
                metricBox(
                    label: "칼로리",
                    value: String(format: "%.0f", workoutManager.totalCalories),
                    unit: "kcal",
                    color: Theme.Colors.neonOrange
                )
                metricBox(
                    label: "평균 페이스",
                    value: formatPace(workoutManager.averagePace),
                    unit: "/km",
                    color: Theme.Colors.neonPurple
                )
            }
            .padding(.horizontal, Theme.Layout.spacingXL)

            Spacer()

            // Controls
            HStack(spacing: Theme.Layout.spacingHuge) {
                // Stop
                Button {
                    workoutManager.stopTracking()
                    milestoneTimer?.invalidate()
                    milestoneTimer = nil
                    voiceManager.announceWorkoutEnd(
                        totalDistance: workoutManager.totalDistance,
                        totalTime: workoutManager.elapsedTime,
                        averagePace: workoutManager.averagePace
                    )
                    withAnimation {
                        showSummary = true
                    }
                } label: {
                    Image(systemName: "stop.fill")
                        .font(.system(size: Theme.FontSize.title))
                        .foregroundColor(Theme.Colors.neonRed)
                        .frame(width: Theme.Layout.controlButtonSmall, height: Theme.Layout.controlButtonSmall)
                        .background(Theme.Colors.neonRed.opacity(0.15))
                        .clipShape(Circle())
                        .overlay(Circle().stroke(Theme.Colors.neonRed.opacity(0.3), lineWidth: 2))
                }

                // Pause/Resume
                Button {
                    isPaused.toggle()
                    if isPaused {
                        workoutManager.pause()
                        voiceManager.announcePause()
                    } else {
                        workoutManager.resume()
                        voiceManager.announceResume()
                    }
                } label: {
                    Image(systemName: isPaused ? "play.fill" : "pause.fill")
                        .font(.system(size: Theme.FontSize.titleLarge))
                        .foregroundColor(.white)
                        .frame(width: Theme.Layout.controlButtonLarge, height: Theme.Layout.controlButtonLarge)
                        .background(
                            LinearGradient(
                                colors: [Theme.Colors.neonCyan, Theme.Colors.neonPurple],
                                startPoint: .topLeading, endPoint: .bottomTrailing
                            )
                        )
                        .clipShape(Circle())
                        .shadow(color: Theme.Colors.neonCyan.opacity(0.5), radius: 16)
                }
            }
            .padding(.bottom, Theme.Layout.startButtonHeight)
        }
    }

    private func metricBox(label: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: Theme.Layout.spacingIconText) {
            Text(label)
                .font(Theme.Fonts.caption(Theme.FontSize.caption))
                .foregroundColor(Theme.Colors.textSecondary)

            HStack(alignment: .lastTextBaseline, spacing: Theme.Layout.spacingXXS) {
                Text(value)
                    .font(Theme.Fonts.metric(Theme.FontSize.metricLarge))
                    .foregroundColor(Theme.Colors.textPrimary)
                    .shadow(color: color.opacity(0.3), radius: 8)
                    .monospacedDigit()

                Text(unit)
                    .font(Theme.Fonts.caption(Theme.FontSize.caption))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, Theme.Layout.spacingL)
        .glassBackground()
    }

    private func formatTime(_ interval: TimeInterval) -> String {
        let hours = Int(interval) / 3600
        let minutes = (Int(interval) % 3600) / 60
        let seconds = Int(interval) % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }

    private func formatPace(_ pace: Double) -> String {
        guard pace > 0 && pace < 100 else { return "-'--\"" }
        let min = Int(pace)
        let sec = Int((pace - Double(min)) * 60)
        return String(format: "%d'%02d\"", min, sec)
    }
}
