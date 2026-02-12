import SwiftUI

// MARK: - Interval Workout Phase
enum IntervalPhase: String {
    case sprint = "SPRINT"
    case recovery = "RECOVERY"

    var label: String {
        switch self {
        case .sprint: return "질주"
        case .recovery: return "회복"
        }
    }

    var emoji: String {
        switch self {
        case .sprint: return "🔥"
        case .recovery: return "❄️"
        }
    }

    var color: Color {
        switch self {
        case .sprint: return Theme.Colors.neonRed
        case .recovery: return Theme.Colors.neonCyan
        }
    }

    var gradient: LinearGradient {
        switch self {
        case .sprint: return Theme.Gradients.fireGradient
        case .recovery: return Theme.Gradients.iceGradient
        }
    }
}

// MARK: - Interval Running View

struct IntervalRunningView: View {
    let config: IntervalConfig
    @Binding var isPresented: Bool

    // MARK: - State
    @StateObject private var locationManager = LocationManager()
    private let voiceManager = VoiceFeedbackManager.shared
    @State private var isStarted = false
    @State private var isPaused = false
    @State private var showSummary = false
    @State private var currentHeartRate: Int = 0

    // Phase tracking
    @State private var currentPhase: IntervalPhase = .sprint
    @State private var currentSet: Int = 1
    @State private var completedLaps: [LapRecord] = []

    // UI state
    @State private var showLapBanner = false
    @State private var lapBannerMessage = ""
    @State private var lapBannerColor: Color = .clear
    @State private var showPaceAlert = false
    @State private var paceAlertMessage = ""
    @State private var showDeleteConfirm = false
    @State private var animatePhase = false

    var body: some View {
        ZStack {
            // Phase-based background
            currentPhase.color.opacity(0.05)
                .ignoresSafeArea()
                .animation(Theme.Animation.slow, value: currentPhase)

            Theme.Colors.background.opacity(0.92)
                .ignoresSafeArea()

            if showSummary {
                RunSummaryView(
                    distance: locationManager.totalDistance,
                    duration: locationManager.elapsedTime,
                    pace: locationManager.averagePace,
                    heartRate: currentHeartRate,
                    calories: locationManager.totalCalories,
                    workoutType: "INTERVAL_TRACK",
                    laps: completedLaps,
                    onDismiss: {
                        isPresented = false
                    }
                )
            } else if !isStarted {
                preStartView
            } else {
                runningContent
            }

            // Lap Banner Overlay
            if showLapBanner {
                VStack {
                    lapBanner
                        .transition(.move(edge: .top).combined(with: .opacity))
                    Spacer()
                }
                .zIndex(10)
            }

            // Pace Alert Overlay
            if showPaceAlert {
                VStack {
                    Spacer()
                    paceAlertBanner
                        .transition(.move(edge: .bottom).combined(with: .opacity))
                        .padding(.bottom, 140)
                }
                .zIndex(10)
            }
        }
    }

    // MARK: - Pre-Start View

    private var preStartView: some View {
        VStack(spacing: 32) {
            Spacer()

            // Config Summary
            VStack(spacing: 16) {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.neonOrange.opacity(0.1))
                        .frame(width: 120, height: 120)
                        .blur(radius: 20)

                    Image(systemName: "flame.fill")
                        .font(.system(size: 52))
                        .foregroundStyle(Theme.Gradients.fireGradient)
                }

                Text("인터벌 러닝")
                    .font(Theme.Fonts.title(26))
                    .foregroundColor(Theme.Colors.textPrimary)

                VStack(spacing: 8) {
                    Text("\(config.totalSets)세트 × \(config.sprintDistance)m")
                        .font(Theme.Fonts.subtitle(18))
                        .foregroundColor(Theme.Colors.textSecondary)

                    HStack(spacing: 20) {
                        Label(config.sprintPaceString, systemImage: "hare.fill")
                            .font(Theme.Fonts.metricSmall(14))
                            .foregroundColor(Theme.Colors.neonRed)

                        Label(config.recoveryPaceString, systemImage: "tortoise.fill")
                            .font(Theme.Fonts.metricSmall(14))
                            .foregroundColor(Theme.Colors.neonCyan)
                    }
                }
            }

            Spacer()

            // Start Button
            Button {
                withAnimation(Theme.Animation.springy) {
                    isStarted = true
                    startTracking()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 22))
                    Text("시작")
                        .font(Theme.Fonts.subtitle(20))
                }
                .foregroundColor(.white)
                .frame(width: 200, height: 60)
                .background(Theme.Gradients.fireGradient)
                .clipShape(Capsule())
                .shadow(color: Theme.Colors.neonOrange.opacity(0.5), radius: 20, y: 4)
            }

            // Back
            Button {
                isPresented = false
            } label: {
                Text("뒤로가기")
                    .font(Theme.Fonts.body(15))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
            .padding(.bottom, 40)
        }
    }

    // MARK: - Running Content

    private var runningContent: some View {
        VStack(spacing: 0) {
            // Phase Header
            phaseHeader
                .padding(.top, 16)

            // Current Lap Distance (Hero)
            VStack(spacing: 4) {
                Text(String(format: "%.0f", locationManager.currentLapDistance))
                    .font(Theme.Fonts.hero(56))
                    .foregroundColor(currentPhase.color)
                    .monospacedDigit()
                    .shadow(color: currentPhase.color.opacity(0.3), radius: 12)
                    .contentTransition(.numericText())

                HStack(spacing: 4) {
                    Text("/ \(config.sprintDistance)m")
                        .font(Theme.Fonts.metricSmall(16))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }
            .padding(.top, 8)

            // Progress bar for current lap
            lapProgressBar
                .padding(.horizontal, 32)
                .padding(.top, 8)

            Spacer()

            // 2x2 Metrics Grid
            metricsGrid
                .padding(.horizontal, 20)

            Spacer()

            // Heart Rate Zone + Set Counter
            HStack(spacing: 16) {
                // Heart Rate
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14))
                        .foregroundColor(Theme.Colors.neonRed)
                    Text(currentHeartRate > 0 ? "\(currentHeartRate)" : "--")
                        .font(Theme.Fonts.metricSmall(18))
                        .foregroundColor(Theme.Colors.textPrimary)
                    Text("bpm")
                        .font(Theme.Fonts.caption(11))
                        .foregroundColor(Theme.Colors.textTertiary)
                }

                Spacer()

                // Set Counter
                HStack(spacing: 4) {
                    Text("\(currentSet)")
                        .font(Theme.Fonts.metric(24))
                        .foregroundColor(currentPhase.color)
                    Text("/\(config.totalSets)")
                        .font(Theme.Fonts.metricSmall(16))
                        .foregroundColor(Theme.Colors.textTertiary)
                    Text("세트")
                        .font(Theme.Fonts.caption(12))
                        .foregroundColor(Theme.Colors.textTertiary)
                }
            }
            .padding(.horizontal, 28)

            // Timer
            Text(formatTime(locationManager.elapsedTime))
                .font(Theme.Fonts.metricSmall(16))
                .foregroundColor(Theme.Colors.textTertiary)
                .monospacedDigit()
                .padding(.top, 8)

            // Controls
            controlButtons
                .padding(.bottom, 40)
                .padding(.top, 12)
        }
    }

    // MARK: - Phase Header

    private var phaseHeader: some View {
        HStack(spacing: 8) {
            Text(currentPhase.emoji)
                .font(.system(size: 18))

            Text(currentPhase.label)
                .font(Theme.Fonts.subtitle(18))
                .foregroundColor(currentPhase.color)

            Spacer()

            // Total distance
            Text(String(format: "%.2fkm", locationManager.totalDistance / 1000))
                .font(Theme.Fonts.metricSmall(14))
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(.horizontal, 28)
        .animation(Theme.Animation.smooth, value: currentPhase)
    }

    // MARK: - Lap Progress Bar

    private var lapProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Theme.Colors.surfaceLight)
                    .frame(height: 6)

                RoundedRectangle(cornerRadius: 4)
                    .fill(currentPhase.color)
                    .frame(
                        width: min(
                            geo.size.width * CGFloat(locationManager.currentLapDistance / Double(config.sprintDistance)),
                            geo.size.width
                        ),
                        height: 6
                    )
                    .animation(Theme.Animation.smooth, value: locationManager.currentLapDistance)
            }
        }
        .frame(height: 6)
    }

    // MARK: - Metrics Grid

    private var metricsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 14) {
            metricCell(
                label: "페이스",
                value: formatPace(locationManager.currentPace),
                unit: "/km",
                color: currentPhase.color
            )
            metricCell(
                label: "평균 페이스",
                value: formatPace(locationManager.averagePace),
                unit: "/km",
                color: Theme.Colors.neonPurple
            )
            metricCell(
                label: "총 거리",
                value: String(format: "%.2f", locationManager.totalDistance / 1000),
                unit: "km",
                color: Theme.Colors.neonGreen
            )
            metricCell(
                label: "목표 차이",
                value: paceDiffString(),
                unit: "초",
                color: paceDiffColor()
            )
        }
    }

    private func metricCell(label: String, value: String, unit: String, color: Color) -> some View {
        VStack(spacing: 6) {
            Text(label)
                .font(Theme.Fonts.caption(12))
                .foregroundColor(Theme.Colors.textSecondary)

            HStack(alignment: .lastTextBaseline, spacing: 2) {
                Text(value)
                    .font(Theme.Fonts.metric(30))
                    .foregroundColor(Theme.Colors.textPrimary)
                    .shadow(color: color.opacity(0.3), radius: 6)
                    .monospacedDigit()

                Text(unit)
                    .font(Theme.Fonts.caption(11))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 14)
        .glassBackground()
    }

    // MARK: - Control Buttons

    private var controlButtons: some View {
        Group {
            if isPaused {
                pausedControls
            } else {
                activeControls
            }
        }
    }

    private var activeControls: some View {
        HStack(spacing: 36) {
            // Lap Record
            Button {
                recordLap()
            } label: {
                Image(systemName: "flag.fill")
                    .font(.system(size: 24))
                    .foregroundColor(Theme.Colors.neonOrange)
                    .frame(width: 64, height: 64)
                    .background(Theme.Colors.neonOrange.opacity(0.15))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Theme.Colors.neonOrange.opacity(0.3), lineWidth: 2))
            }

            // Pause
            Button {
                isPaused = true
                pauseTracking()
            } label: {
                Image(systemName: "pause.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(currentPhase.gradient)
                    .clipShape(Circle())
                    .shadow(color: currentPhase.color.opacity(0.5), radius: 16)
            }
        }
    }

    private var pausedControls: some View {
        HStack(spacing: 36) {
            // Delete
            Button {
                showDeleteConfirm = true
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: 22))
                    .foregroundColor(Theme.Colors.neonRed)
                    .frame(width: 64, height: 64)
                    .background(Theme.Colors.neonRed.opacity(0.15))
                    .clipShape(Circle())
                    .overlay(Circle().stroke(Theme.Colors.neonRed.opacity(0.3), lineWidth: 2))
            }
            .alert("운동을 삭제할까요?", isPresented: $showDeleteConfirm) {
                Button("삭제", role: .destructive) {
                    isPresented = false
                }
                Button("취소", role: .cancel) {}
            } message: {
                Text("기록이 모두 사라집니다.")
            }

            // Resume / Long-press End
            Button {
                isPaused = false
                resumeTracking()
            } label: {
                Image(systemName: "play.fill")
                    .font(.system(size: 28))
                    .foregroundColor(.white)
                    .frame(width: 80, height: 80)
                    .background(Theme.Gradients.cyanGlow)
                    .clipShape(Circle())
                    .shadow(color: Theme.Colors.neonCyan.opacity(0.5), radius: 16)
            }
            .simultaneousGesture(
                LongPressGesture(minimumDuration: 1.5)
                    .onEnded { _ in
                        endWorkout()
                    }
            )

            // End button (explicit)
            Button {
                endWorkout()
            } label: {
                VStack(spacing: 4) {
                    Image(systemName: "stop.fill")
                        .font(.system(size: 22))
                    Text("종료")
                        .font(Theme.Fonts.caption(11))
                }
                .foregroundColor(Theme.Colors.neonYellow)
                .frame(width: 64, height: 64)
                .background(Theme.Colors.neonYellow.opacity(0.15))
                .clipShape(Circle())
                .overlay(Circle().stroke(Theme.Colors.neonYellow.opacity(0.3), lineWidth: 2))
            }
        }
    }

    // MARK: - Lap Banner

    private var lapBanner: some View {
        HStack(spacing: 12) {
            Image(systemName: "flag.checkered")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(.white)

            Text(lapBannerMessage)
                .font(Theme.Fonts.subtitle(15))
                .foregroundColor(.white)

            Spacer()
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: Theme.Radius.large)
                .fill(lapBannerColor.opacity(0.85))
        )
        .padding(.horizontal, 20)
        .padding(.top, 8)
    }

    // MARK: - Pace Alert Banner

    private var paceAlertBanner: some View {
        HStack(spacing: 8) {
            Image(systemName: "bell.fill")
                .font(.system(size: 14))
            Text(paceAlertMessage)
                .font(Theme.Fonts.subtitle(14))
        }
        .foregroundColor(.black)
        .padding(.horizontal, 20)
        .padding(.vertical, 10)
        .background(
            Capsule()
                .fill(Theme.Colors.neonYellow)
        )
    }

    // MARK: - Tracking Control

    private func startTracking() {
        locationManager.startTracking()
        voiceManager.announceIntervalStart(sets: config.totalSets, distance: config.sprintDistance)
        // 자동 랩 + 페이스 알림 체크용 타이머
        autoLapTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                // Auto-lap check
                if locationManager.currentLapDistance >= Double(config.sprintDistance) {
                    recordLap()
                }
                // Pace alert check
                checkPaceAlert()
            }
        }
    }

    private func stopTracking() {
        locationManager.stopTracking()
        autoLapTimer?.invalidate()
        autoLapTimer = nil
    }

    private func pauseTracking() {
        locationManager.pause()
        voiceManager.announcePause()
        autoLapTimer?.invalidate()
        autoLapTimer = nil
    }

    private func resumeTracking() {
        locationManager.resume()
        voiceManager.announceResume()
        autoLapTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                if locationManager.currentLapDistance >= Double(config.sprintDistance) {
                    recordLap()
                }
                checkPaceAlert()
            }
        }
    }

    @State private var autoLapTimer: Timer?

    // MARK: - Lap Recording

    private func recordLap() {
        let lapNumber = completedLaps.count + 1
        let lapDist = locationManager.currentLapDistance
        let totalDist = locationManager.totalDistance
        let elapsed = locationManager.elapsedTime
        let lapDuration = lapDist > 0 && totalDist > 0 ? (lapDist / (totalDist / elapsed)) : 0
        let lapPace = lapDist > 0 ? (lapDuration / 60.0) / (lapDist / 1000.0) : 0

        let lap = LapRecord(
            id: UUID(),
            number: lapNumber,
            distance: lapDist,
            duration: lapDuration,
            averagePace: lapPace,
            averageHeartRate: currentHeartRate,
            lapType: currentPhase.rawValue
        )

        completedLaps.append(lap)

        // 음성 안내: 랩 완료
        voiceManager.announceLap(
            lapNumber: lapNumber,
            pace: lapPace,
            distance: lapDist,
            isRecoveryLap: currentPhase == .recovery
        )

        // Show banner
        let phaseEmoji = currentPhase.emoji
        let phaseLabel = currentPhase.label
        lapBannerMessage = "\(phaseEmoji) \(phaseLabel) #\(currentSet) — \(String(format: "%.0fm", lapDist))"
        lapBannerColor = currentPhase.color

        withAnimation(Theme.Animation.springy) {
            showLapBanner = true
        }

        // Auto-hide banner
        DispatchQueue.main.asyncAfter(deadline: .now() + 4) {
            withAnimation(Theme.Animation.smooth) {
                showLapBanner = false
            }
        }

        // Toggle phase
        locationManager.resetLapDistance()
        if currentPhase == .sprint {
            currentPhase = .recovery
            voiceManager.announcePhaseChange(toSprint: false, setNumber: currentSet, totalSets: config.totalSets)
        } else {
            currentPhase = .sprint
            if currentSet < config.totalSets {
                currentSet += 1
                voiceManager.announcePhaseChange(toSprint: true, setNumber: currentSet, totalSets: config.totalSets)
            } else {
                // All sets completed
                voiceManager.announceAllSetsComplete(totalSets: config.totalSets)
                endWorkout()
            }
        }
    }

    // MARK: - Pace Alert

    private func checkPaceAlert() {
        let targetPace = currentPhase == .sprint
            ? config.sprintPace
            : config.recoveryPace

        guard locationManager.currentPace > 0 else { return }

        let diffSeconds = (locationManager.currentPace - targetPace) * 60

        if diffSeconds > Double(config.paceAlertThreshold) {
            paceAlertMessage = "⚠️ 느림 (+\(Int(diffSeconds))초)"
            voiceManager.announcePaceAlert(isSlow: true, diffSeconds: Int(diffSeconds))
            showPaceAlertBriefly()
        } else if diffSeconds < -Double(config.paceAlertThreshold) {
            paceAlertMessage = "⚡ 빠름 (\(Int(diffSeconds))초)"
            voiceManager.announcePaceAlert(isSlow: false, diffSeconds: Int(diffSeconds))
            showPaceAlertBriefly()
        }
    }

    private func showPaceAlertBriefly() {
        guard !showPaceAlert else { return }
        withAnimation(Theme.Animation.springy) {
            showPaceAlert = true
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            withAnimation(Theme.Animation.smooth) {
                showPaceAlert = false
            }
        }
    }

    // MARK: - End Workout

    private func endWorkout() {
        stopTracking()
        voiceManager.announceWorkoutEnd(
            totalDistance: locationManager.totalDistance,
            totalTime: locationManager.elapsedTime,
            averagePace: locationManager.averagePace
        )
        withAnimation(Theme.Animation.springy) {
            showSummary = true
        }
    }

    // MARK: - Formatting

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

    private func paceDiffString() -> String {
        let targetPace = currentPhase == .sprint
            ? config.sprintPace
            : config.recoveryPace
        guard locationManager.currentPace > 0 else { return "0" }
        let diffSec = Int((locationManager.currentPace - targetPace) * 60)
        if diffSec > 0 {
            return "+\(diffSec)"
        } else {
            return "\(diffSec)"
        }
    }

    private func paceDiffColor() -> Color {
        let targetPace = currentPhase == .sprint
            ? config.sprintPace
            : config.recoveryPace
        guard locationManager.currentPace > 0 else { return Theme.Colors.neonGreen }
        let diffSec = abs((locationManager.currentPace - targetPace) * 60)
        if diffSec <= Double(config.paceAlertThreshold) {
            return Theme.Colors.neonGreen
        } else {
            return Theme.Colors.neonYellow
        }
    }
}
