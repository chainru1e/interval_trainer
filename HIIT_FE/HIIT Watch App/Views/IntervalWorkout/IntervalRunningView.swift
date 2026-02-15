//
//  IntervalRunningView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct IntervalRunningView: View {
    let config: IntervalConfig

    @StateObject private var intervalManager: IntervalWorkoutManager
    @Environment(\.dismiss) private var dismiss
    @State private var showingSummary = false
    @State private var showingLapConfirm = false
    @State private var pendingLap: Lap?
    @State private var lastLapTriggerTime: Date = .distantPast
    @State private var showLapBanner = false
    @State private var lastRecordedLap: Lap?
    @State private var lapBannerTimer: Timer?

    // UI 강제 업데이트용 타이머
    @State private var refreshTimer: Timer?
    @State private var refreshTrigger = false

    init(config: IntervalConfig) {
        self.config = config
        _intervalManager = StateObject(wrappedValue: IntervalWorkoutManager(config: config, type: .intervalTrack))
    }

    // 더블탭/버튼 → 확인 시트 띄우기
    private func triggerLapConfirm() {
        let now = Date()
        guard now.timeIntervalSince(lastLapTriggerTime) >= 1.0 else { return }
        guard intervalManager.isRunning else { return }
        lastLapTriggerTime = now
        pendingLap = intervalManager.previewLap()
        HapticHelper.click()
        showingLapConfirm = true
    }

    // 확인 → 실제 랩 기록
    private func confirmLap() {
        let wasRecoveryPhase = intervalManager.currentPhase == .recovery

        let lap = intervalManager.recordLap()
        HapticHelper.success()
        showingLapConfirm = false
        pendingLap = nil

        if let lap = lap {
            lastRecordedLap = lap
            showLapBanner = true

            let isRecoveryLap = wasRecoveryPhase
            VoiceFeedbackManager.shared.announceLap(
                lapNumber: intervalManager.completedSprintLaps,
                pace: lap.averagePace,
                distance: lap.distance,
                isRecoveryLap: isRecoveryLap
            )

            lapBannerTimer?.invalidate()
            lapBannerTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { _ in
                DispatchQueue.main.async {
                    showLapBanner = false
                }
            }
        }
    }

    // 취소
    private func cancelLap() {
        showingLapConfirm = false
        pendingLap = nil
    }

    // 랩 배너 닫기
    private func closeLapBanner() {
        lapBannerTimer?.invalidate()
        lapBannerTimer = nil
        showLapBanner = false
    }

    // 랩 기록 (확인 없이 바로)
    private func recordLapWithBanner() {
        let wasRecoveryPhase = intervalManager.currentPhase == .recovery

        if let lap = intervalManager.recordLap() {
            lastRecordedLap = lap
            showLapBanner = true
            HapticHelper.success()

            let isRecoveryLap = wasRecoveryPhase
            VoiceFeedbackManager.shared.announceLap(
                lapNumber: intervalManager.completedSprintLaps,
                pace: lap.averagePace,
                distance: lap.distance,
                isRecoveryLap: isRecoveryLap
            )

            lapBannerTimer?.invalidate()
            lapBannerTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { _ in
                DispatchQueue.main.async {
                    showLapBanner = false
                }
            }
        }
    }

    var body: some View {
        Group {
            if !intervalManager.isRunning && intervalManager.duration == 0 {
                startView
                    .navigationTitle("인터벌")
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                garminStyleWorkoutView
                    .navigationBarHidden(true)
                    .edgesIgnoringSafeArea(.all)
            }
        }
        .onChange(of: intervalManager.currentPace) {
            intervalManager.checkPaceAlert()
        }
        .sheet(isPresented: $showingLapConfirm) {
            LapConfirmView(
                lap: pendingLap,
                phase: intervalManager.currentPhase,
                onConfirm: confirmLap,
                onCancel: cancelLap
            )
        }
        .fullScreenCover(isPresented: $showingSummary) {
            WorkoutSummaryView(workoutData: intervalManager.getWorkoutData()) {
                showingSummary = false
                dismiss()
            }
        }
        .onAppear {
            startRefreshTimer()
        }
        .onDisappear {
            stopRefreshTimer()
        }
        .id(refreshTrigger)
    }

    // MARK: - Refresh Timer (UI 강제 업데이트)
    private func startRefreshTimer() {
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            DispatchQueue.main.async {
                refreshTrigger.toggle()
            }
        }
    }

    private func stopRefreshTimer() {
        refreshTimer?.invalidate()
        refreshTimer = nil
    }

    // MARK: - Start View (적응형)
    private var startView: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let iconSize = min(h * 0.15, 36.0)
            let titleSize = min(h * 0.07, 14.0)
            let infoSize = min(h * 0.055, 12.0)
            let smallSize = min(h * 0.045, 10.0)
            let btnFontSize = min(h * 0.07, 14.0)
            let btnPadding = min(h * 0.04, 10.0)

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: h * 0.025) {
                    Spacer(minLength: 0)

                    Image(systemName: "repeat.circle.fill")
                        .font(.system(size: iconSize))
                        .foregroundColor(WatchTheme.Colors.neonOrange)
                        .shadow(color: WatchTheme.Colors.neonOrange.opacity(0.5), radius: 8)

                    Text("\(config.totalSets)세트 × \(config.sprintDistance)m")
                        .font(.system(size: titleSize, weight: .semibold))
                        .foregroundColor(WatchTheme.Colors.neonOrange)

                    HStack(spacing: 8) {
                        HStack(spacing: 2) {
                            Text("질주")
                                .font(.system(size: smallSize))
                                .foregroundColor(WatchTheme.Colors.textSecondary)
                            Text(IntervalConfig.paceString(from: config.sprintPaceSeconds))
                                .font(.system(size: infoSize, weight: .bold))
                                .foregroundColor(WatchTheme.Colors.neonRed)
                        }

                        HStack(spacing: 2) {
                            Text("회복")
                                .font(.system(size: smallSize))
                                .foregroundColor(WatchTheme.Colors.textSecondary)
                            Text(IntervalConfig.paceString(from: config.recoveryPaceSeconds))
                                .font(.system(size: infoSize, weight: .bold))
                                .foregroundColor(WatchTheme.Colors.neonCyan)
                        }
                    }

                    Text("알람: ±\(config.paceAlertThreshold)초")
                        .font(.system(size: smallSize))
                        .foregroundColor(WatchTheme.Colors.neonYellow)

                    Spacer(minLength: 0)

                    Button {
                        intervalManager.startWorkout(type: .intervalTrack)
                        HapticHelper.start()
                    } label: {
                        Text("시작하기")
                            .font(.system(size: btnFontSize, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, btnPadding)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(WatchTheme.Colors.neonOrange)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.bottom, h * 0.04)
                }
                .frame(width: geo.size.width, height: h)
            }
        }
    }

    // MARK: - 인터벌 전용 운동 화면
    private var garminStyleWorkoutView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            // 레이아웃 비율
            let buttonAreaH: CGFloat = WatchTheme.Layout.buttonAreaHeight
            let hrSectionH: CGFloat = WatchTheme.Layout.hrSectionHeight
            let bannerH: CGFloat = (intervalManager.isPaceAlert || showLapBanner) ? WatchTheme.Layout.bannerHeight : 0
            let topSectionH: CGFloat = WatchTheme.Layout.topSectionHeight
            let availableH = h - buttonAreaH - hrSectionH - bannerH - topSectionH
            let gridCellH = availableH / 2

            let bigFontSize = WatchTheme.FontScale.big(w)
            let fontSize = WatchTheme.FontScale.medium(w)
            let labelSize = WatchTheme.FontScale.label(w)

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // 페이스 알람 배너
                    if intervalManager.isPaceAlert {
                        HStack(spacing: 4) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: 12))
                            Text(intervalManager.paceAlertMessage)
                                .font(.system(size: 14, weight: .bold))
                            Spacer()
                            Text("\(intervalManager.completedSprintLaps)/\(config.totalSets)")
                                .font(.system(size: 12, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, 12)
                        .frame(maxWidth: .infinity)
                        .frame(height: WatchTheme.Layout.bannerHeight)
                        .background(WatchTheme.Colors.neonYellow)
                    }
                    // 랩 배너
                    else if showLapBanner, let lap = lastRecordedLap {
                        LapBannerView(
                            lap: lap,
                            onClose: closeLapBanner,
                            accentColor: intervalManager.currentPhase == .sprint ? WatchTheme.Colors.neonRed : WatchTheme.Colors.neonCyan
                        )
                        .frame(height: WatchTheme.Layout.bannerHeight)
                    }

                    // 상단: 현재 랩 거리 (크게) + 타이머 (작게)
                    VStack(spacing: 2) {
                        HStack(alignment: .firstTextBaseline, spacing: 4) {
                            Text(String(format: "%.0f", intervalManager.currentLapDistance))
                                .font(.system(size: bigFontSize, weight: .bold, design: .rounded))
                                .foregroundColor(intervalManager.currentPhase.color)
                            Text("/")
                                .font(.system(size: bigFontSize * 0.6, weight: .medium))
                                .foregroundColor(WatchTheme.Colors.textTertiary)
                            Text("\(config.sprintDistance)")
                                .font(.system(size: bigFontSize * 0.6, weight: .medium, design: .rounded))
                                .foregroundColor(WatchTheme.Colors.textTertiary)
                            Text("m")
                                .font(.system(size: labelSize))
                                .foregroundColor(WatchTheme.Colors.textTertiary)
                        }

                        Text(intervalManager.duration.toTimeString(includeHours: false))
                            .font(.system(size: labelSize + 2, weight: .medium, design: .rounded))
                            .foregroundColor(WatchTheme.Colors.textSecondary)
                    }
                    .frame(height: topSectionH)

                    // 2x2 데이터 그리드
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            GarminDataCell(
                                label: "PACE",
                                value: intervalManager.currentPace.toPaceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )

                            Rectangle().fill(WatchTheme.Colors.neonOrange.opacity(0.4)).frame(width: 1)

                            GarminDataCell(
                                label: "AVG PACE",
                                value: intervalManager.averagePace.toPaceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )
                        }
                        .frame(height: gridCellH)

                        Rectangle().fill(WatchTheme.Colors.neonOrange.opacity(0.4)).frame(height: 1)

                        HStack(spacing: 0) {
                            GarminDataCell(
                                label: "DISTANCE",
                                value: intervalManager.distance.toDistanceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )

                            Rectangle().fill(WatchTheme.Colors.neonOrange.opacity(0.4)).frame(width: 1)

                            // 목표 대비 페이스 차이
                            VStack(spacing: 1) {
                                Text("DIFF")
                                    .font(.system(size: labelSize, weight: .medium))
                                    .foregroundColor(WatchTheme.Colors.textTertiary)

                                let diff = intervalManager.paceDifferenceSeconds
                                let diffText = diff == 0 ? "0s" : (diff > 0 ? "+\(diff)s" : "\(diff)s")
                                let diffColor: Color = diff > 5 ? WatchTheme.Colors.neonRed : (diff < -5 ? WatchTheme.Colors.neonCyan : WatchTheme.Colors.neonGreen)

                                Text(diffText)
                                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                                    .foregroundColor(diffColor)
                            }
                            .frame(maxWidth: .infinity, maxHeight: .infinity)
                        }
                        .frame(height: gridCellH)
                    }
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        recordLapWithBanner()
                    }

                    // 심박수 존 바 + 심박수 + 세트 카운터
                    HStack(spacing: 6) {
                        HStack(spacing: 2) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 10))
                                .foregroundColor(WatchTheme.Colors.neonRed)
                            Text("\(Int(intervalManager.heartRate))")
                                .font(.system(size: 12, weight: .bold, design: .rounded))
                                .foregroundColor(WatchTheme.Colors.neonRed)
                        }

                        HeartRateZoneBar(currentHeartRate: intervalManager.heartRate)
                            .frame(height: 6)

                        Text("\(intervalManager.completedSprintLaps)/\(config.totalSets)")
                            .font(.system(size: 11, weight: .bold))
                            .foregroundColor(WatchTheme.Colors.neonOrange)
                    }
                    .frame(height: hrSectionH)
                    .padding(.horizontal, 6)

                    Spacer(minLength: 0)

                    // 컨트롤 버튼
                    controlButtons
                        .frame(height: buttonAreaH)
                }
                .frame(width: w, height: h)
            }
        }
    }

    // MARK: - Control Buttons (나이키 런 클럽 스타일)
    private var controlButtons: some View {
        Group {
            if intervalManager.isRunning {
                HStack(spacing: 16) {
                    Button {
                        recordLapWithBanner()
                    } label: {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonOrange)
                    .frame(width: WatchTheme.Layout.controlButton, height: WatchTheme.Layout.controlButton)

                    Button {
                        intervalManager.pauseWorkout()
                        HapticHelper.click()
                    } label: {
                        Image(systemName: "pause.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonYellow)
                    .frame(width: WatchTheme.Layout.controlButton, height: WatchTheme.Layout.controlButton)
                }
            } else {
                HStack(spacing: 16) {
                    Button {
                        intervalManager.discardWorkout()
                        HapticHelper.stop()
                        dismiss()
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonRed)
                    .frame(width: WatchTheme.Layout.controlButton, height: WatchTheme.Layout.controlButton)

                    ResumeButtonView(
                        onTap: {
                            intervalManager.resumeWorkout()
                            HapticHelper.start()
                        },
                        onLongPress: {
                            intervalManager.endWorkout()
                            HapticHelper.success()
                            showingSummary = true
                        }
                    )
                }
            }
        }
    }
}

// MARK: - 재시작 버튼 (탭 + 롱프레스 지원)
struct ResumeButtonView: View {
    let onTap: () -> Void
    let onLongPress: () -> Void

    @State private var isPressed = false
    @State private var longPressTimer: Timer?

    var body: some View {
        Image(systemName: "play.fill")
            .font(.system(size: 16))
            .foregroundColor(.white)
            .frame(width: WatchTheme.Layout.controlButton, height: WatchTheme.Layout.controlButton)
            .background(isPressed ? WatchTheme.Colors.neonGreen.opacity(0.7) : WatchTheme.Colors.neonGreen)
            .clipShape(Circle())
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .shadow(color: WatchTheme.Colors.neonGreen.opacity(0.4), radius: 4)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed {
                            isPressed = true
                            longPressTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: false) { _ in
                                DispatchQueue.main.async {
                                    onLongPress()
                                    isPressed = false
                                }
                            }
                        }
                    }
                    .onEnded { _ in
                        longPressTimer?.invalidate()
                        longPressTimer = nil

                        if isPressed {
                            onTap()
                        }
                        isPressed = false
                    }
            )
            .animation(.easeInOut(duration: 0.1), value: isPressed)
    }
}

// MARK: - 랩 확인 시트
struct LapConfirmView: View {
    let lap: Lap?
    let phase: IntervalPhase
    let onConfirm: () -> Void
    let onCancel: () -> Void

    private var phaseColor: Color {
        phase == .sprint ? WatchTheme.Colors.neonRed : WatchTheme.Colors.neonCyan
    }

    var body: some View {
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            VStack(spacing: 12) {
                // 페이즈 표시
                Text(phase.rawValue)
                    .font(WatchTheme.Fonts.subtitle())
                    .foregroundColor(phaseColor)

                if let lap = lap {
                    // 랩 거리
                    HStack {
                        Text("거리")
                            .font(WatchTheme.Fonts.body())
                            .foregroundColor(WatchTheme.Colors.textSecondary)
                        Spacer()
                        Text(String(format: "%.0fm", lap.distance))
                            .font(WatchTheme.Fonts.subtitle(18))
                            .foregroundColor(WatchTheme.Colors.textPrimary)
                    }

                    // 랩 시간
                    HStack {
                        Text("시간")
                            .font(WatchTheme.Fonts.body())
                            .foregroundColor(WatchTheme.Colors.textSecondary)
                        Spacer()
                        Text(lap.duration.toTimeString(includeHours: false))
                            .font(WatchTheme.Fonts.subtitle(18))
                            .foregroundColor(WatchTheme.Colors.textPrimary)
                    }

                    // 랩 페이스
                    HStack {
                        Text("페이스")
                            .font(WatchTheme.Fonts.body())
                            .foregroundColor(WatchTheme.Colors.textSecondary)
                        Spacer()
                        Text(lap.averagePace.toPaceString())
                            .font(WatchTheme.Fonts.subtitle(18))
                            .foregroundColor(phaseColor)
                    }
                }

                Spacer().frame(height: 8)

                // 확인 버튼
                Button {
                    onConfirm()
                } label: {
                    Text("기록")
                        .font(WatchTheme.Fonts.subtitle())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            RoundedRectangle(cornerRadius: 20)
                                .fill(WatchTheme.Colors.neonOrange)
                        )
                }
                .buttonStyle(.plain)

                // 취소 버튼
                Button {
                    onCancel()
                } label: {
                    Text("취소")
                        .font(WatchTheme.Fonts.body())
                        .foregroundColor(WatchTheme.Colors.textTertiary)
                }
                .buttonStyle(.plain)
            }
            .padding()
        }
    }
}

#Preview {
    NavigationStack {
        IntervalRunningView(config: IntervalConfig.defaultConfig)
    }
}
