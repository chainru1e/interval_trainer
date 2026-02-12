//
//  TrackRunningView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct TrackRunningView: View {
    @StateObject private var workoutManager = WorkoutManager()
    @Environment(\.dismiss) private var dismiss
    @State private var showingSummary = false

    // 랩 배너 관련
    @State private var showLapBanner = false
    @State private var lastRecordedLap: Lap?
    @State private var lapBannerTimer: Timer?

    var body: some View {
        Group {
            if !workoutManager.isRunning && workoutManager.duration == 0 {
                startView
                    .navigationTitle("트랙 러닝")
                    .navigationBarTitleDisplayMode(.inline)
            } else {
                workoutView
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
            let iconSize = min(h * 0.22, 45.0)
            let titleSize = min(h * 0.085, 17.0)
            let descSize = min(h * 0.055, 11.0)
            let btnFontSize = min(h * 0.075, 15.0)
            let btnPadding = min(h * 0.045, 11.0)

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: h * 0.035) {
                    Spacer()

                    Image(systemName: "figure.track.and.field")
                        .font(.system(size: iconSize))
                        .foregroundColor(WatchTheme.Colors.neonPurple)
                        .shadow(color: WatchTheme.Colors.neonPurple.opacity(0.5), radius: 8)

                    Text("트랙 러닝")
                        .font(.system(size: titleSize, weight: .bold))
                        .foregroundColor(WatchTheme.Colors.textPrimary)

                    Text("랩 단위로 기록합니다")
                        .font(.system(size: descSize))
                        .foregroundColor(WatchTheme.Colors.textSecondary)
                        .multilineTextAlignment(.center)

                    Spacer()

                    Button {
                        workoutManager.startWorkout(type: .track)
                        HapticHelper.start()
                    } label: {
                        Text("시작하기")
                            .font(.system(size: btnFontSize, weight: .bold))
                            .foregroundColor(.white)
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, btnPadding)
                            .background(
                                RoundedRectangle(cornerRadius: 20)
                                    .fill(WatchTheme.Colors.neonPurple)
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

    // MARK: - Workout View (가민 스타일)
    private var workoutView: some View {
        GeometryReader { geo in
            let w = geo.size.width
            let h = geo.size.height

            // 레이아웃 비율
            let buttonAreaH: CGFloat = 55
            let hrSectionH: CGFloat = 30
            let bannerH: CGFloat = showLapBanner ? 50 : 0
            let timerH: CGFloat = 40
            let availableH = h - buttonAreaH - hrSectionH - bannerH - timerH
            let gridCellH = availableH / 2

            let bigFontSize = min(w * 0.18, 32.0)
            let fontSize = min(w * 0.12, 22.0)
            let labelSize = min(w * 0.05, 9.0)

            ZStack {
                WatchTheme.Colors.background.ignoresSafeArea()

                VStack(spacing: 0) {
                    // 랩 배너
                    if showLapBanner, let lap = lastRecordedLap {
                        LapBannerView(lap: lap, onClose: closeLapBanner, accentColor: WatchTheme.Colors.neonPurple)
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

                            Rectangle().fill(WatchTheme.Colors.neonPurple.opacity(0.4)).frame(width: 1)

                            GarminDataCell(
                                label: "AVERAGE PACE",
                                value: workoutManager.averagePace.toPaceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )
                        }
                        .frame(height: gridCellH)

                        Rectangle().fill(WatchTheme.Colors.neonPurple.opacity(0.4)).frame(height: 1)

                        HStack(spacing: 0) {
                            GarminDataCell(
                                label: "DISTANCE",
                                value: workoutManager.distance.toDistanceString(),
                                fontSize: fontSize,
                                labelSize: labelSize
                            )

                            Rectangle().fill(WatchTheme.Colors.neonPurple.opacity(0.4)).frame(width: 1)

                            GarminDataCell(
                                label: "LAPS",
                                value: "\(workoutManager.laps.count)",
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

    // MARK: - Control Buttons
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
                    .tint(WatchTheme.Colors.neonPurple)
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

// MARK: - 랩 배너 뷰 (거리, 페이스, 시간 표시)
struct LapBannerView: View {
    let lap: Lap
    let onClose: () -> Void
    var accentColor: Color = WatchTheme.Colors.neonPurple

    private var distanceText: String {
        if lap.distance >= 1000 {
            return String(format: "%.2fkm", lap.distance / 1000.0)
        } else {
            return String(format: "%.0fm", lap.distance)
        }
    }

    var body: some View {
        HStack(spacing: 6) {
            // 랩 번호
            Text("LAP \(lap.number)")
                .font(.system(size: 11, weight: .bold))
                .foregroundColor(.white.opacity(0.9))

            Spacer()

            // 거리
            Text(distanceText)
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            // 페이스 (크게)
            Text(lap.averagePace.toPaceString())
                .font(.system(size: 18, weight: .bold, design: .rounded))
                .foregroundColor(.white)

            // 시간
            Text(lap.duration.toTimeString(includeHours: false))
                .font(.system(size: 13, weight: .semibold, design: .rounded))
                .foregroundColor(.white.opacity(0.85))

            // 닫기 버튼
            Button {
                onClose()
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .font(.system(size: 16))
                    .foregroundColor(.white.opacity(0.6))
            }
            .buttonStyle(.plain)
        }
        .padding(.horizontal, 10)
        .padding(.vertical, 6)
        .background(accentColor)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        TrackRunningView()
    }
}
