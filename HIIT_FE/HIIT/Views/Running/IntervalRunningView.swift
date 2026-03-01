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
    @StateObject private var workoutManager = iPhoneWorkoutManager()
    @ObservedObject private var appSettings = iPhoneAppSettings.shared
    private let voiceManager = VoiceFeedbackManager.shared
    @State private var isStarted = false
    @State private var isPaused = false
    @State private var showSummary = false

    // Phase tracking
    @State private var currentPhase: IntervalPhase = .sprint
    @State private var currentSet: Int = 1
    @State private var completedLaps: [LapRecord] = []

    // Lap time tracking
    @State private var lapStartTime: Date?
    @State private var currentLapElapsed: TimeInterval = 0
    @State private var lapPausedDuration: TimeInterval = 0
    @State private var lapPauseStart: Date?

    // UI state
    @State private var showLapBanner = false
    @State private var lastLapRecord: LapRecord?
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
                    distance: workoutManager.totalDistance,
                    duration: workoutManager.elapsedTime,
                    pace: workoutManager.averagePace,
                    heartRate: Int(workoutManager.heartRate),
                    calories: workoutManager.totalCalories,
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
                        .padding(.bottom, Theme.Layout.scaled(140))
                }
                .zIndex(10)
            }
        }
    }

    // MARK: - Pre-Start View

    private var preStartView: some View {
        VStack(spacing: Theme.Layout.spacingXXL) {
            Spacer()

            // Config Summary
            VStack(spacing: Theme.Layout.spacingL) {
                ZStack {
                    Circle()
                        .fill(Theme.Colors.neonOrange.opacity(0.1))
                        .frame(width: Theme.Layout.preStartCircle, height: Theme.Layout.preStartCircle)
                        .blur(radius: 20)

                    Image(systemName: "flame.fill")
                        .font(.system(size: Theme.FontSize.hero))
                        .foregroundStyle(Theme.Gradients.fireGradient)
                }

                Text("인터벌 러닝")
                    .font(Theme.Fonts.title(Theme.FontSize.title))
                    .foregroundColor(Theme.Colors.textPrimary)

                VStack(spacing: Theme.Layout.spacingS) {
                    Text("\(config.totalSets)세트 × \(config.sprintDistance)m")
                        .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                        .foregroundColor(Theme.Colors.textSecondary)

                    HStack(spacing: Theme.Layout.paddingH) {
                        Label(config.sprintPaceString, systemImage: "hare.fill")
                            .font(Theme.Fonts.metricSmall(Theme.FontSize.captionLarge))
                            .foregroundColor(Theme.Colors.neonRed)

                        Label(config.recoveryPaceString, systemImage: "tortoise.fill")
                            .font(Theme.Fonts.metricSmall(Theme.FontSize.captionLarge))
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
                HStack(spacing: Theme.Layout.scaled(10)) {
                    Image(systemName: "play.fill")
                        .font(.system(size: Theme.FontSize.metricSmall))
                    Text("시작")
                        .font(Theme.Fonts.subtitle(Theme.FontSize.metricSmall))
                }
                .foregroundColor(.white)
                .frame(width: Theme.Layout.startButtonWidth, height: Theme.Layout.startButtonHeight)
                .background(Theme.Gradients.fireGradient)
                .clipShape(Capsule())
                .shadow(color: Theme.Colors.neonOrange.opacity(0.5), radius: 20, y: 4)
            }

            // Back
            Button {
                isPresented = false
            } label: {
                Text("뒤로가기")
                    .font(Theme.Fonts.body(Theme.FontSize.bodySmall))
                    .foregroundColor(Theme.Colors.textTertiary)
            }
            .padding(.bottom, Theme.Layout.spacingHuge)
        }
    }

    // MARK: - Running Content

    private var runningContent: some View {
        VStack(spacing: 0) {
            // Phase Header
            phaseHeader
                .padding(.top, Theme.Layout.spacingL)

            // Progress bar for current lap
            lapProgressBar
                .padding(.horizontal, Theme.Layout.paddingHLarge)
                .padding(.top, Theme.Layout.spacingS)

            // Adaptive Data Grid
            GeometryReader { geo in
                iPhoneAdaptiveDataGrid(
                    fields: appSettings.intervalDataFields,
                    context: buildDataContext(),
                    availableWidth: geo.size.width,
                    availableHeight: geo.size.height
                )
            }
            .padding(.top, Theme.Layout.spacingXS)

            // Timer
            Text(formatTime(workoutManager.elapsedTime))
                .font(Theme.Fonts.metricSmall(Theme.FontSize.body))
                .foregroundColor(Theme.Colors.textTertiary)
                .monospacedDigit()
                .padding(.top, Theme.Layout.spacingS)

            // Controls
            controlButtons
                .padding(.bottom, Theme.Layout.spacingHuge)
                .padding(.top, Theme.Layout.spacingM)
        }
    }

    // MARK: - Phase Header

    private var phaseHeader: some View {
        HStack(spacing: Theme.Layout.spacingS) {
            Text(currentPhase.emoji)
                .font(.system(size: Theme.FontSize.subtitle))

            Text(currentPhase.label)
                .font(Theme.Fonts.subtitle(Theme.FontSize.subtitle))
                .foregroundColor(currentPhase.color)

            Spacer()

            // Total distance
            Text(String(format: "%.2fkm", workoutManager.totalDistance / 1000))
                .font(Theme.Fonts.metricSmall(Theme.FontSize.captionLarge))
                .foregroundColor(Theme.Colors.textSecondary)
        }
        .padding(.horizontal, Theme.Layout.scaled(28))
        .animation(Theme.Animation.smooth, value: currentPhase)
    }

    // MARK: - Lap Progress Bar

    private var lapProgressBar: some View {
        GeometryReader { geo in
            ZStack(alignment: .leading) {
                RoundedRectangle(cornerRadius: 4)
                    .fill(Theme.Colors.surfaceLight)
                    .frame(height: Theme.Layout.progressBarHeight)

                RoundedRectangle(cornerRadius: 4)
                    .fill(currentPhase.color)
                    .frame(
                        width: min(
                            geo.size.width * CGFloat(workoutManager.currentLapDistance / Double(config.sprintDistance)),
                            geo.size.width
                        ),
                        height: Theme.Layout.progressBarHeight
                    )
                    .animation(Theme.Animation.smooth, value: workoutManager.currentLapDistance)
            }
        }
        .frame(height: Theme.Layout.progressBarHeight)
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
        HStack(spacing: Theme.Layout.controlSpacing) {
            // Lap Record
            Button {
                recordLap()
            } label: {
                Image(systemName: "flag.fill")
                    .font(.system(size: Theme.FontSize.title))
                    .foregroundColor(Theme.Colors.neonOrange)
                    .frame(width: Theme.Layout.controlButtonSmall, height: Theme.Layout.controlButtonSmall)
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
                    .font(.system(size: Theme.FontSize.titleLarge))
                    .foregroundColor(.white)
                    .frame(width: Theme.Layout.controlButtonLarge, height: Theme.Layout.controlButtonLarge)
                    .background(currentPhase.gradient)
                    .clipShape(Circle())
                    .shadow(color: currentPhase.color.opacity(0.5), radius: 16)
            }
        }
    }

    private var pausedControls: some View {
        HStack(spacing: Theme.Layout.controlSpacing) {
            // Delete
            Button {
                showDeleteConfirm = true
            } label: {
                Image(systemName: "trash.fill")
                    .font(.system(size: Theme.FontSize.metricSmall))
                    .foregroundColor(Theme.Colors.neonRed)
                    .frame(width: Theme.Layout.controlButtonSmall, height: Theme.Layout.controlButtonSmall)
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
                    .font(.system(size: Theme.FontSize.titleLarge))
                    .foregroundColor(.white)
                    .frame(width: Theme.Layout.controlButtonLarge, height: Theme.Layout.controlButtonLarge)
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
                VStack(spacing: Theme.Layout.spacingXS) {
                    Image(systemName: "stop.fill")
                        .font(.system(size: Theme.FontSize.metricSmall))
                    Text("종료")
                        .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                }
                .foregroundColor(Theme.Colors.neonOrange)
                .frame(width: Theme.Layout.controlButtonSmall, height: Theme.Layout.controlButtonSmall)
                .background(Theme.Colors.neonOrange.opacity(0.15))
                .clipShape(Circle())
                .overlay(Circle().stroke(Theme.Colors.neonOrange.opacity(0.3), lineWidth: 2))
            }
        }
    }

    // MARK: - Lap Banner

    private var lapBanner: some View {
        Group {
            if let lap = lastLapRecord {
                HStack(spacing: 0) {
                    // LAP 번호
                    Text("LAP \(lap.number)")
                        .font(Theme.Fonts.subtitle(Theme.FontSize.bodySmall))
                        .foregroundColor(.white.opacity(0.9))

                    Spacer()

                    // 거리
                    Text(String(format: "%.0fm", lap.distance))
                        .font(Theme.Fonts.metricSmall(Theme.FontSize.bodySmall))
                        .foregroundColor(.white.opacity(0.85))

                    // 구분선
                    Rectangle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 1, height: Theme.FontSize.body)
                        .padding(.horizontal, Theme.Layout.spacingM)

                    // 랩 페이스 (핵심 정보 - 강조)
                    Text(formatPace(lap.averagePace))
                        .font(Theme.Fonts.metric(Theme.FontSize.subtitle))
                        .foregroundColor(.white)

                    Text("/km")
                        .font(Theme.Fonts.caption(Theme.FontSize.unitLabel))
                        .foregroundColor(.white.opacity(0.7))

                    // 구분선
                    Rectangle()
                        .fill(.white.opacity(0.3))
                        .frame(width: 1, height: Theme.FontSize.body)
                        .padding(.horizontal, Theme.Layout.spacingM)

                    // 랩 시간
                    Text(formatTime(lap.duration))
                        .font(Theme.Fonts.metricSmall(Theme.FontSize.bodySmall))
                        .foregroundColor(.white.opacity(0.85))
                }
                .padding(.horizontal, Theme.Layout.paddingH)
                .padding(.vertical, Theme.Layout.spacingCardInner)
                .background(
                    RoundedRectangle(cornerRadius: Theme.Radius.large)
                        .fill(lapBannerColor.opacity(0.85))
                )
                .padding(.horizontal, Theme.Layout.paddingH)
                .padding(.top, Theme.Layout.spacingS)
            }
        }
    }

    // MARK: - Pace Alert Banner

    private var paceAlertBanner: some View {
        HStack(spacing: Theme.Layout.spacingS) {
            Image(systemName: "bell.fill")
                .font(.system(size: Theme.FontSize.captionLarge))
            Text(paceAlertMessage)
                .font(Theme.Fonts.subtitle(Theme.FontSize.captionLarge))
        }
        .foregroundColor(.black)
        .padding(.horizontal, Theme.Layout.paddingH)
        .padding(.vertical, Theme.Layout.scaled(10))
        .background(
            Capsule()
                .fill(Theme.Colors.neonOrange)
        )
    }

    // MARK: - Tracking Control

    private func startTracking() {
        workoutManager.startTracking()
        lapStartTime = Date()
        currentLapElapsed = 0
        lapPausedDuration = 0
        voiceManager.announceIntervalStart(sets: config.totalSets, distance: config.sprintDistance)
        // 자동 랩 + 페이스 알림 체크용 타이머
        autoLapTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                // Lap time update
                if let start = lapStartTime {
                    currentLapElapsed = Date().timeIntervalSince(start) - lapPausedDuration
                }
                // Auto-lap check
                if workoutManager.currentLapDistance >= Double(config.sprintDistance) {
                    recordLap()
                }
                // Pace alert check
                checkPaceAlert()
            }
        }
    }

    private func stopTracking() {
        workoutManager.stopTracking()
        autoLapTimer?.invalidate()
        autoLapTimer = nil
    }

    private func pauseTracking() {
        workoutManager.pause()
        lapPauseStart = Date()
        voiceManager.announcePause()
        autoLapTimer?.invalidate()
        autoLapTimer = nil
    }

    private func resumeTracking() {
        workoutManager.resume()
        if let pauseStart = lapPauseStart {
            lapPausedDuration += Date().timeIntervalSince(pauseStart)
        }
        lapPauseStart = nil
        voiceManager.announceResume()
        autoLapTimer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { _ in
            Task { @MainActor in
                // Lap time update
                if let start = lapStartTime {
                    currentLapElapsed = Date().timeIntervalSince(start) - lapPausedDuration
                }
                if workoutManager.currentLapDistance >= Double(config.sprintDistance) {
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
        let lapDist = workoutManager.currentLapDistance
        let totalDist = workoutManager.totalDistance
        let elapsed = workoutManager.elapsedTime
        let lapDuration = lapDist > 0 && totalDist > 0 ? (lapDist / (totalDist / elapsed)) : 0
        let lapPace = lapDist > 0 ? (lapDuration / 60.0) / (lapDist / 1000.0) : 0

        let lap = LapRecord(
            id: UUID(),
            number: lapNumber,
            distance: lapDist,
            duration: lapDuration,
            averagePace: lapPace,
            averageHeartRate: Int(workoutManager.heartRate),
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
        lastLapRecord = lap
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
        workoutManager.resetLapDistance()
        lapStartTime = Date()
        currentLapElapsed = 0
        lapPausedDuration = 0
        lapPauseStart = nil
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

        guard workoutManager.currentPace > 0 else { return }

        let diffSeconds = (workoutManager.currentPace - targetPace) * 60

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
            totalDistance: workoutManager.totalDistance,
            totalTime: workoutManager.elapsedTime,
            averagePace: workoutManager.averagePace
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
        guard workoutManager.currentPace > 0 else { return "0" }
        let diffSec = Int((workoutManager.currentPace - targetPace) * 60)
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
        guard workoutManager.currentPace > 0 else { return Theme.Colors.neonGreen }
        let diffSec = abs((workoutManager.currentPace - targetPace) * 60)
        if diffSec <= Double(config.paceAlertThreshold) {
            return Theme.Colors.neonGreen
        } else {
            return Theme.Colors.neonOrange
        }
    }

    // MARK: - Data Context

    private func buildDataContext() -> IntervalDataContext {
        IntervalDataContext(
            lapTime: currentLapElapsed,
            lapDistance: workoutManager.currentLapDistance,
            sprintDistance: config.sprintDistance,
            totalSets: config.totalSets,
            currentSet: currentSet,
            currentPhase: currentPhase,
            pace: workoutManager.currentPace,
            avgPace: workoutManager.averagePace,
            totalDistance: workoutManager.totalDistance,
            paceDiffSeconds: computePaceDiff(),
            heartRate: workoutManager.heartRate,
            duration: workoutManager.elapsedTime,
            calories: workoutManager.totalCalories
        )
    }

    private func computePaceDiff() -> Int {
        guard workoutManager.currentPace > 0 else { return 0 }
        let targetPace = currentPhase == .sprint ? config.sprintPace : config.recoveryPace
        return Int((workoutManager.currentPace - targetPace) * 60)
    }
}
