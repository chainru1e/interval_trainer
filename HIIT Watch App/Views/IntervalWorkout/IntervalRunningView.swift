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
        // 현재 페이즈 저장 (recordLap 호출 후 페이즈가 변경되므로)
        let wasRecoveryPhase = intervalManager.currentPhase == .recovery

        let lap = intervalManager.recordLap()
        HapticHelper.success()
        showingLapConfirm = false
        pendingLap = nil

        // 랩 배너 표시 (5초 후 자동 숨김)
        if let lap = lap {
            lastRecordedLap = lap
            showLapBanner = true

            // 음성 피드백 (회복 랩은 음성 제외, 스프린트 랩만 개수에 포함)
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
        // 현재 페이즈 저장 (recordLap 호출 후 페이즈가 변경되므로)
        let wasRecoveryPhase = intervalManager.currentPhase == .recovery

        if let lap = intervalManager.recordLap() {
            lastRecordedLap = lap
            showLapBanner = true
            HapticHelper.success()

            // 음성 피드백 (회복 랩은 음성 제외, 스프린트 랩만 개수에 포함)
            // recordLap() 호출 후 페이즈가 토글되므로, wasRecoveryPhase가 true면 방금 기록한 것이 회복 랩
            let isRecoveryLap = wasRecoveryPhase
            VoiceFeedbackManager.shared.announceLap(
                lapNumber: intervalManager.completedSprintLaps,  // 스프린트 랩만 카운트
                pace: lap.averagePace,
                distance: lap.distance,
                isRecoveryLap: isRecoveryLap
            )

            // 5초 후 자동 숨김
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
        .onChange(of: intervalManager.currentPace) { _ in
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
        .id(refreshTrigger)  // 강제 리프레시 트리거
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

            VStack(spacing: h * 0.025) {
                Spacer(minLength: 0)

                Image(systemName: "repeat.circle.fill")
                    .font(.system(size: iconSize))
                    .foregroundColor(.orange)

                Text("\(config.totalSets)세트 × \(config.sprintDistance)m")
                    .font(.system(size: titleSize, weight: .semibold))
                    .foregroundColor(.orange)

                HStack(spacing: 8) {
                    HStack(spacing: 2) {
                        Text("질주")
                            .font(.system(size: smallSize))
                            .foregroundColor(.secondary)
                        Text(IntervalConfig.paceString(from: config.sprintPaceSeconds))
                            .font(.system(size: infoSize, weight: .bold))
                            .foregroundColor(.red)
                    }

                    HStack(spacing: 2) {
                        Text("회복")
                            .font(.system(size: smallSize))
                            .foregroundColor(.secondary)
                        Text(IntervalConfig.paceString(from: config.recoveryPaceSeconds))
                            .font(.system(size: infoSize, weight: .bold))
                            .foregroundColor(.blue)
                    }
                }

                Text("알람: ±\(config.paceAlertThreshold)초")
                    .font(.system(size: smallSize))
                    .foregroundColor(.yellow)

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
                                .fill(Color.orange)
                        )
                }
                .buttonStyle(.plain)
                .padding(.horizontal, 12)
                .padding(.bottom, h * 0.04)
            }
            .frame(width: geo.size.width, height: h)
        }
    }

    // MARK: - 인터벌 전용 운동 화면
    private var garminStyleWorkoutView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            // 레이아웃 비율
            let buttonAreaH: CGFloat = 55
            let hrSectionH: CGFloat = 28
            let bannerH: CGFloat = (intervalManager.isPaceAlert || showLapBanner) ? 50 : 0
            let topSectionH: CGFloat = 50  // 랩 거리 + 타이머
            let availableH = h - buttonAreaH - hrSectionH - bannerH - topSectionH
            let gridCellH = availableH / 2

            let bigFontSize = min(w * 0.16, 28.0)
            let fontSize = min(w * 0.12, 22.0)
            let labelSize = min(w * 0.05, 9.0)

            VStack(spacing: 0) {
                // 페이스 알람 배너
                if intervalManager.isPaceAlert {
                    HStack(spacing: 4) {
                        Image(systemName: "exclamationmark.triangle.fill")
                            .font(.system(size: 12))
                        Text(intervalManager.paceAlertMessage)
                            .font(.system(size: 14, weight: .bold))
                        Spacer()
                        // 세트 카운터
                        Text("\(intervalManager.completedSprintLaps)/\(config.totalSets)")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .foregroundColor(.black)
                    .padding(.horizontal, 12)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(Color.yellow)
                }
                // 랩 배너 (X버튼으로 닫기 가능)
                else if showLapBanner, let lap = lastRecordedLap {
                    LapBannerView(lap: lap, onClose: closeLapBanner, accentColor: intervalManager.currentPhase == .sprint ? .red : .blue)
                        .frame(height: 50)
                }

                // 상단: 현재 랩 거리 (크게) + 타이머 (작게)
                VStack(spacing: 2) {
                    // 현재 랩 거리 / 목표 거리
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(String(format: "%.0f", intervalManager.currentLapDistance))
                            .font(.system(size: bigFontSize, weight: .bold, design: .rounded))
                            .foregroundColor(intervalManager.currentPhase.color)
                        Text("/")
                            .font(.system(size: bigFontSize * 0.6, weight: .medium))
                            .foregroundColor(.secondary)
                        Text("\(config.sprintDistance)")
                            .font(.system(size: bigFontSize * 0.6, weight: .medium, design: .rounded))
                            .foregroundColor(.secondary)
                        Text("m")
                            .font(.system(size: labelSize))
                            .foregroundColor(.secondary)
                    }

                    // 타이머 (작게)
                    Text(intervalManager.duration.toTimeString(includeHours: false))
                        .font(.system(size: labelSize + 2, weight: .medium, design: .rounded))
                        .foregroundColor(.secondary)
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

                        Rectangle().fill(Color.red.opacity(0.6)).frame(width: 1)

                        GarminDataCell(
                            label: "AVG PACE",
                            value: intervalManager.averagePace.toPaceString(),
                            fontSize: fontSize,
                            labelSize: labelSize
                        )
                    }
                    .frame(height: gridCellH)

                    Rectangle().fill(Color.red.opacity(0.6)).frame(height: 1)

                    HStack(spacing: 0) {
                        GarminDataCell(
                            label: "DISTANCE",
                            value: intervalManager.distance.toDistanceString(),
                            fontSize: fontSize,
                            labelSize: labelSize
                        )

                        Rectangle().fill(Color.red.opacity(0.6)).frame(width: 1)

                        // 목표 대비 페이스 차이
                        VStack(spacing: 1) {
                            Text("DIFF")
                                .font(.system(size: labelSize, weight: .medium))
                                .foregroundColor(.secondary)

                            let diff = intervalManager.paceDifferenceSeconds
                            let diffText = diff == 0 ? "0s" : (diff > 0 ? "+\(diff)s" : "\(diff)s")
                            let diffColor: Color = diff > 5 ? .red : (diff < -5 ? .blue : .green)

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
                    // 심박수
                    HStack(spacing: 2) {
                        Image(systemName: "heart.fill")
                            .font(.system(size: 10))
                            .foregroundColor(.red)
                        Text("\(Int(intervalManager.heartRate))")
                            .font(.system(size: 12, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                    }

                    // 존 바
                    HeartRateZoneBar(currentHeartRate: intervalManager.heartRate)
                        .frame(height: 6)

                    // 세트 카운터
                    Text("\(intervalManager.completedSprintLaps)/\(config.totalSets)")
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.orange)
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

    // MARK: - Control Buttons (나이키 런 클럽 스타일)
    private var controlButtons: some View {
        Group {
            if intervalManager.isRunning {
                // 러닝 중: 랩 + 일시정지
                HStack(spacing: 16) {
                    Button {
                        recordLapWithBanner()
                    } label: {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.orange)
                    .frame(width: 44, height: 44)

                    Button {
                        intervalManager.pauseWorkout()
                        HapticHelper.click()
                    } label: {
                        Image(systemName: "pause.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.yellow)
                    .frame(width: 44, height: 44)
                }
            } else {
                // 일시정지 중: 삭제 + 재시작
                HStack(spacing: 16) {
                    // 삭제(종료) 버튼
                    Button {
                        intervalManager.discardWorkout()
                        HapticHelper.stop()
                        dismiss()
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .frame(width: 44, height: 44)

                    // 재시작 버튼 (길게 누르면 저장) - 커스텀 뷰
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
            .frame(width: 44, height: 44)
            .background(isPressed ? Color.green.opacity(0.7) : Color.green)
            .clipShape(Circle())
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .gesture(
                DragGesture(minimumDistance: 0)
                    .onChanged { _ in
                        if !isPressed {
                            isPressed = true
                            // 1초 타이머 시작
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
                            // 1초 전에 손 뗌 = 탭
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
        phase == .sprint ? .red : .blue
    }

    var body: some View {
        VStack(spacing: 12) {
            // 페이즈 표시
            Text(phase.rawValue)
                .font(.system(size: 14, weight: .bold))
                .foregroundColor(phaseColor)

            if let lap = lap {
                // 랩 거리
                HStack {
                    Text("거리")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(String(format: "%.0fm", lap.distance))
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                // 랩 시간
                HStack {
                    Text("시간")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(lap.duration.toTimeString(includeHours: false))
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(.white)
                }

                // 랩 페이스
                HStack {
                    Text("페이스")
                        .font(.system(size: 13))
                        .foregroundColor(.secondary)
                    Spacer()
                    Text(lap.averagePace.toPaceString())
                        .font(.system(size: 18, weight: .bold, design: .rounded))
                        .foregroundColor(phaseColor)
                }
            }

            Spacer().frame(height: 8)

            // 확인 버튼
            Button {
                onConfirm()
            } label: {
                Text("기록")
                    .font(.system(size: 16, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 20)
                            .fill(Color.orange)
                    )
            }
            .buttonStyle(.plain)

            // 취소 버튼
            Button {
                onCancel()
            } label: {
                Text("취소")
                    .font(.system(size: 14, weight: .medium))
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding()
    }
}

#Preview {
    NavigationStack {
        IntervalRunningView(config: IntervalConfig.defaultConfig)
    }
}
