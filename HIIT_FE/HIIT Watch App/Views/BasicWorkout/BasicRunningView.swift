//
//  BasicRunningView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct BasicRunningView: View {
    var isTreadmill: Bool = false

    @StateObject private var workoutManager = WorkoutManager()
    @Environment(\.dismiss) private var dismiss
    @State private var showingSummary = false

    // 랩 배너 관련
    @State private var showLapBanner = false
    @State private var lastRecordedLap: Lap?
    @State private var lapBannerTimer: Timer?

    private var workoutType: WorkoutType {
        isTreadmill ? .treadmill : .basic
    }

    private var title: String {
        isTreadmill ? "트레드밀" : "야외 러닝"
    }

    private var accentColor: Color {
        isTreadmill ? WatchTheme.Colors.neonCyan : WatchTheme.Colors.neonGreen
    }

    var body: some View {
        Group {
            if !workoutManager.isRunning && workoutManager.duration == 0 {
                startView
                    .navigationTitle(title)
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                garminStyleWorkoutView
                    .navigationBarHidden(true)
                    .edgesIgnoringSafeArea(.all)
            }
        }
        .fullScreenCover(isPresented: $showingSummary) {
            WorkoutSummaryView(workoutData: workoutManager.getWorkoutData()) {
                showingSummary = false
                dismiss()
            }
        }
    }

    // 랩 기록 함수
    private func recordLapWithBanner() {
        if let lap = workoutManager.recordLap() {
            lastRecordedLap = lap
            showLapBanner = true
            HapticHelper.success()

            // 음성 피드백
            VoiceFeedbackManager.shared.announceLap(
                lapNumber: lap.number,
                pace: lap.averagePace,
                distance: lap.distance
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

    // 랩 배너 닫기
    private func closeLapBanner() {
        lapBannerTimer?.invalidate()
        lapBannerTimer = nil
        showLapBanner = false
    }

    // MARK: - Start View (적응형)
    private var startView: some View {
        GeometryReader { geo in
            let h = geo.size.height
            let iconSize = min(h * 0.25, 50.0)
            let titleSize = min(h * 0.09, 18.0)
            let descSize = min(h * 0.06, 11.0)
            let btnFontSize = min(h * 0.08, 16.0)
            let btnPadding = min(h * 0.05, 12.0)

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: h * 0.04) {
                    Spacer()

                    Image(systemName: isTreadmill ? "figure.run.treadmill" : "figure.run")
                        .font(.system(size: iconSize))
                        .foregroundColor(accentColor)
                        .shadow(color: accentColor.opacity(0.5), radius: 8)

                    Text(title)
                        .font(.system(size: titleSize, weight: .bold))
                        .foregroundColor(WatchTheme.Colors.textPrimary)

                    Text(isTreadmill ? "트레드밀에서 러닝을 기록합니다" : "GPS로 거리와 페이스를 측정합니다")
                        .font(.system(size: descSize))
                        .foregroundColor(WatchTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, 8)

                    Spacer()

                    Button {
                        workoutManager.startWorkout(type: workoutType)
                        HapticHelper.start()
                    } label: {
                        Text("시작하기")
                            .font(.system(size: btnFontSize, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, btnPadding)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(accentColor)
                            )
                    }
                    .buttonStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.bottom, h * 0.05)
                }
                .frame(width: geo.size.width, height: h)
            }
        }
    }

    // MARK: - Garmin Style Workout View (가민 스타일)
    private var garminStyleWorkoutView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            // 레이아웃 비율
            let buttonAreaH: CGFloat = 55
            let hrSectionH: CGFloat = 30
            let bannerH: CGFloat = (showLapBanner || workoutManager.showAutoLapBanner) ? 50 : 0
            let timerH: CGFloat = 40
            let availableH = h - buttonAreaH - hrSectionH - bannerH - timerH
            let gridCellH = availableH / 2

            let bigFontSize = min(w * 0.18, 32.0)
            let fontSize = min(w * 0.12, 22.0)
            let labelSize = min(w * 0.05, 9.0)

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // 수동 랩 배너 (우선)
                    if showLapBanner, let lap = lastRecordedLap {
                        LapBannerView(lap: lap, onClose: closeLapBanner, accentColor: accentColor)
                            .frame(height: 50)
                    }
                    // 자동 랩 배너
                    else if workoutManager.showAutoLapBanner, let lap = workoutManager.lastAutoLap {
                        LapBannerView(lap: lap, onClose: { workoutManager.showAutoLapBanner = false }, accentColor: accentColor)
                            .frame(height: 50)
                    }

                    // 상단: 타이머 (크게)
                    VStack(spacing: 0) {
                        Text("TIMER")
                            .font(.system(size: labelSize, weight: .medium))
                            .foregroundColor(WatchTheme.Colors.textTertiary)
                        Text(workoutManager.duration.toTimeString(includeHours: false))
                            .font(.system(size: bigFontSize, weight: .bold, design: .rounded))
                            .foregroundColor(WatchTheme.Colors.textPrimary)
                    }
                    .frame(height: timerH)

                    // 2x2 데이터 그리드 (네온 테두리 스타일)
                    VStack(spacing: 0) {
                        HStack(spacing: 0) {
                            GarminDataCell(
                                label: "PACE",
                                value: workoutManager.currentPace.toPaceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )

                            Rectangle().fill(WatchTheme.Colors.neonOrange.opacity(0.4)).frame(width: 1)

                            GarminDataCell(
                                label: "AVERAGE PACE",
                                value: workoutManager.averagePace.toPaceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )
                        }
                        .frame(height: gridCellH)

                        Rectangle().fill(WatchTheme.Colors.neonOrange.opacity(0.4)).frame(height: 1)

                        HStack(spacing: 0) {
                            GarminDataCell(
                                label: "DISTANCE",
                                value: workoutManager.distance.toDistanceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )

                            Rectangle().fill(WatchTheme.Colors.neonOrange.opacity(0.4)).frame(width: 1)

                            GarminDataCell(
                                label: "CADENCE",
                                value: "\(workoutManager.cadence)",
                                fontSize: fontSize,
                                labelSize: labelSize
                            )
                        }
                        .frame(height: gridCellH)
                    }

                    // 심박수 존 바 + 심박수
                    VStack(spacing: 2) {
                        HeartRateZoneBar(currentHeartRate: workoutManager.heartRate)
                            .frame(height: 8)
                            .padding(.horizontal, 8)

                        HStack(spacing: 4) {
                            Image(systemName: "heart.fill")
                                .font(.system(size: 12))
                                .foregroundColor(WatchTheme.Colors.neonRed)
                            Text("\(Int(workoutManager.heartRate))")
                                .font(.system(size: 16, weight: .bold, design: .rounded))
                                .foregroundColor(WatchTheme.Colors.neonRed)
                        }
                    }
                    .frame(height: hrSectionH)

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
            if workoutManager.isRunning {
                // 러닝 중: 랩 + 일시정지
                HStack(spacing: 16) {
                    Button {
                        recordLapWithBanner()
                    } label: {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonCyan)
                    .frame(width: 44, height: 44)

                    Button {
                        workoutManager.pauseWorkout()
                        HapticHelper.click()
                    } label: {
                        Image(systemName: "pause.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonYellow)
                    .frame(width: 44, height: 44)
                }
            } else {
                // 일시정지 중: 삭제 + 재시작
                HStack(spacing: 16) {
                    // 삭제(종료) 버튼
                    Button {
                        workoutManager.discardWorkout()
                        HapticHelper.stop()
                        dismiss()
                    } label: {
                        Image(systemName: "trash.fill")
                            .font(.system(size: 16))
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonRed)
                    .frame(width: 44, height: 44)

                    // 재시작 버튼 (길게 누르면 저장) - 커스텀 뷰
                    ResumeButtonView(
                        onTap: {
                            workoutManager.resumeWorkout()
                            HapticHelper.start()
                        },
                        onLongPress: {
                            workoutManager.endWorkout()
                            HapticHelper.success()
                            showingSummary = true
                        }
                    )
                }
            }
        }
    }
}

// MARK: - Adaptive Data Field (적응형)
struct AdaptiveDataField: View {
    let label: String
    let value: String
    let unit: String
    let color: Color
    let fontSize: CGFloat
    let labelSize: CGFloat

    var body: some View {
        VStack(spacing: 2) {
            Text(label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textTertiary)
                .textCase(.uppercase)
                .lineLimit(1)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: fontSize, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: fontSize * 0.4, weight: .medium))
                        .foregroundColor(WatchTheme.Colors.textSecondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

// MARK: - Garmin Data Field (기존 호환)
struct GarminDataField: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        AdaptiveDataField(
            label: label,
            value: value,
            unit: unit,
            color: color,
            fontSize: 32,
            labelSize: 10
        )
    }
}

// MARK: - Garmin Data Cell (가민 스타일 셀)
struct GarminDataCell: View {
    let label: String
    let value: String
    let fontSize: CGFloat
    let labelSize: CGFloat

    var body: some View {
        VStack(spacing: 1) {
            Text(label)
                .font(.system(size: labelSize, weight: .medium))
                .foregroundColor(WatchTheme.Colors.textTertiary)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Text(value)
                .font(.system(size: fontSize, weight: .bold, design: .rounded))
                .foregroundColor(WatchTheme.Colors.textPrimary)
                .minimumScaleFactor(0.6)
                .lineLimit(1)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        BasicRunningView()
    }
}
