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
    @ObservedObject private var settings = AppSettings.shared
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

                    HStack(spacing: WatchTheme.Layout.spacingM) {
                        HStack(spacing: WatchTheme.Layout.scaled(2)) {
                            Text("질주")
                                .font(.system(size: smallSize))
                                .foregroundColor(WatchTheme.Colors.textSecondary)
                            Text(IntervalConfig.paceString(from: config.sprintPaceSeconds))
                                .font(.system(size: infoSize, weight: .bold))
                                .foregroundColor(WatchTheme.Colors.neonRed)
                        }

                        HStack(spacing: WatchTheme.Layout.scaled(2)) {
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
                                RoundedRectangle(cornerRadius: WatchTheme.Layout.cornerRadiusLarge)
                                    .fill(WatchTheme.Colors.neonOrange)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, WatchTheme.Layout.spacingL)
                    .padding(.bottom, h * 0.04)
                }
                .frame(width: geo.size.width, height: h)
            }
        }
    }

    // MARK: - 인터벌 전용 운동 화면 (반응형 커스텀 데이터 필드)
    private var garminStyleWorkoutView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            // 반응형 레이아웃 비율
            let buttonAreaH = h * 0.27
            let hrBarH = h * 0.04
            let bannerH: CGFloat = (intervalManager.isPaceAlert || showLapBanner) ? h * 0.12 : 0
            let dataAreaH = h - buttonAreaH - hrBarH - bannerH

            // 반응형 배너 폰트
            let bannerFontSize = w * 0.08
            let bannerSmallSize = w * 0.065

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // 페이스 알람 배너
                    if intervalManager.isPaceAlert {
                        HStack(spacing: w * 0.02) {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .font(.system(size: bannerSmallSize))
                            Text(intervalManager.paceAlertMessage)
                                .font(.system(size: bannerFontSize, weight: .bold))
                            Spacer()
                            Text("\(intervalManager.completedSprintLaps)/\(config.totalSets)")
                                .font(.system(size: bannerSmallSize, weight: .bold))
                        }
                        .foregroundColor(.black)
                        .padding(.horizontal, w * 0.06)
                        .frame(maxWidth: .infinity)
                        .frame(height: bannerH)
                        .background(WatchTheme.Colors.neonYellow)
                    }
                    // 랩 배너
                    else if showLapBanner, let lap = lastRecordedLap {
                        LapBannerView(
                            lap: lap,
                            onClose: closeLapBanner,
                            accentColor: intervalManager.currentPhase == .sprint ? WatchTheme.Colors.neonRed : WatchTheme.Colors.neonCyan
                        )
                        .frame(height: bannerH)
                    }

                    // 커스텀 데이터 필드 영역
                    AdaptiveDataGrid(
                        fields: settings.intervalDataFields,
                        manager: intervalManager,
                        config: config,
                        availableWidth: w,
                        availableHeight: dataAreaH
                    )
                    .contentShape(Rectangle())
                    .onTapGesture(count: 2) {
                        recordLapWithBanner()
                    }

                    // 심박수 존 바 (고정, 최소 크기)
                    HeartRateZoneBar(currentHeartRate: intervalManager.heartRate)
                        .frame(height: hrBarH)
                        .padding(.horizontal, w * 0.04)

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
                HStack(spacing: WatchTheme.Layout.spacingXL) {
                    Button {
                        recordLapWithBanner()
                    } label: {
                        Image(systemName: "flag.fill")
                            .font(.system(size: WatchTheme.FontSize.controlIcon))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonOrange)
                    .frame(width: WatchTheme.Layout.controlButton, height: WatchTheme.Layout.controlButton)

                    Button {
                        intervalManager.pauseWorkout()
                        HapticHelper.click()
                    } label: {
                        Image(systemName: "pause.fill")
                            .font(.system(size: WatchTheme.FontSize.controlIcon))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonYellow)
                    .frame(width: WatchTheme.Layout.controlButton, height: WatchTheme.Layout.controlButton)
                }
            } else {
                HStack(spacing: WatchTheme.Layout.spacingXL) {
                    Button {
                        intervalManager.discardWorkout()
                        HapticHelper.stop()
                        dismiss()
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: WatchTheme.FontSize.controlIcon))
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
            .font(.system(size: WatchTheme.FontSize.controlIcon))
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

            VStack(spacing: WatchTheme.Layout.spacingL) {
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
                            .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.summaryButton))
                            .foregroundColor(WatchTheme.Colors.textPrimary)
                    }

                    // 랩 시간
                    HStack {
                        Text("시간")
                            .font(WatchTheme.Fonts.body())
                            .foregroundColor(WatchTheme.Colors.textSecondary)
                        Spacer()
                        Text(lap.duration.toTimeString(includeHours: false))
                            .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.summaryButton))
                            .foregroundColor(WatchTheme.Colors.textPrimary)
                    }

                    // 랩 페이스
                    HStack {
                        Text("페이스")
                            .font(WatchTheme.Fonts.body())
                            .foregroundColor(WatchTheme.Colors.textSecondary)
                        Spacer()
                        Text(lap.averagePace.toPaceString())
                            .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.summaryButton))
                            .foregroundColor(phaseColor)
                    }
                }

                Spacer().frame(height: WatchTheme.Layout.spacingM)

                // 확인 버튼
                Button {
                    onConfirm()
                } label: {
                    Text("기록")
                        .font(WatchTheme.Fonts.subtitle())
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, WatchTheme.Layout.paddingH)
                        .background(
                            RoundedRectangle(cornerRadius: WatchTheme.Layout.cornerRadiusLarge)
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
