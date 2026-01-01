//
//  IntervalRunningView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct IntervalRunningView: View {
    let config: IntervalConfig
    let isTrack: Bool

    @StateObject private var intervalManager: IntervalWorkoutManager
    @Environment(\.dismiss) private var dismiss
    @State private var showingSummary = false
    @State private var previousPhase: IntervalPhase?

    init(config: IntervalConfig, isTrack: Bool) {
        self.config = config
        self.isTrack = isTrack

        let workoutType: WorkoutType = isTrack ? .intervalTrack : .intervalOutdoor
        _intervalManager = StateObject(wrappedValue: IntervalWorkoutManager(config: config, type: workoutType))
    }

    var body: some View {
        VStack(spacing: 0) {
            if !intervalManager.isRunning && intervalManager.duration == 0 {
                startView
                    .transition(.opacity.combined(with: .scale))
            } else {
                garminStyleWorkoutView
                    .transition(.opacity.combined(with: .move(edge: .trailing)))
            }
        }
        .animation(.easeInOut(duration: 0.3), value: intervalManager.isRunning || intervalManager.duration > 0)
        .navigationTitle(isTrack ? "트랙 인터벌" : "야외 인터벌")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(intervalManager.isRunning)
        .sheet(isPresented: $showingSummary) {
            WorkoutSummaryView(workoutData: intervalManager.getWorkoutData())
                .onDisappear {
                    dismiss()
                }
        }
        .onChange(of: intervalManager.currentPhase) { newPhase in
            if let previous = previousPhase, previous != newPhase {
                HapticHelper.success()
            }
            previousPhase = newPhase
        }
    }

    // MARK: - Start View
    private var startView: some View {
        VStack(spacing: 24) {
            Spacer()

            Image(systemName: isTrack ? "repeat.circle.fill" : "bolt.circle.fill")
                .font(.system(size: 70))
                .foregroundColor(.orange)
                .symbolEffect(.bounce, value: intervalManager.isRunning)
                .accessibilityHidden(true)

            Text(isTrack ? "트랙 인터벌" : "야외 인터벌")
                .font(.system(size: 22, weight: .bold))
                .accessibilityAddTraits(.isHeader)

            VStack(spacing: 12) {
                Text("\(config.totalSets)세트 × \(isTrack ? "400m" : "1km")")
                    .font(.system(size: 17, weight: .semibold))
                    .foregroundColor(.orange)
                    .accessibilityLabel("\(config.totalSets)세트, 각 \(isTrack ? "400미터" : "1킬로미터")")

                HStack(spacing: 20) {
                    VStack(spacing: 4) {
                        Text("질주")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(config.sprintPace.toPaceString())
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.red)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("질주 페이스 \(config.sprintPace.toPaceString())")

                    Divider()
                        .frame(height: 30)

                    VStack(spacing: 4) {
                        Text("회복")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundColor(.secondary)
                        Text(config.recoveryPace.toPaceString())
                            .font(.system(size: 16, weight: .bold, design: .rounded))
                            .foregroundColor(.blue)
                    }
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel("회복 페이스 \(config.recoveryPace.toPaceString())")
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12)
                        .fill(Color.gray.opacity(0.15))
                )
            }

            HStack(spacing: 6) {
                Image(systemName: "info.circle.fill")
                    .font(.system(size: 12))
                    .foregroundColor(.orange)
                Text("랩 버튼으로 \(isTrack ? "400m" : "1km") 완주 기록")
                    .font(.system(size: 12))
                    .foregroundColor(.secondary)
            }
            .accessibilityElement(children: .combine)

            Spacer()

            Button {
                withAnimation(.spring(response: 0.4, dampingFraction: 0.6)) {
                    intervalManager.startWorkout(type: isTrack ? .intervalTrack : .intervalOutdoor)
                    HapticHelper.start()
                }
            } label: {
                HStack(spacing: 10) {
                    Image(systemName: "play.fill")
                        .font(.system(size: 16, weight: .bold))
                    Text("시작하기")
                        .font(.system(size: 19, weight: .bold))
                }
                .foregroundColor(.white)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 18)
                .background(
                    RoundedRectangle(cornerRadius: 28)
                        .fill(
                            LinearGradient(
                                colors: [Color.orange, Color.orange.opacity(0.85)],
                                startPoint: .topLeading,
                                endPoint: .bottomTrailing
                            )
                        )
                        .shadow(color: .orange.opacity(0.4), radius: 10, y: 5)
                )
            }
            .buttonStyle(.plain)
            .accessibilityLabel("운동 시작하기")
            .padding(.horizontal, 16)
            .padding(.bottom, 24)
        }
    }

    // MARK: - Garmin Style + Interval Info
    private var garminStyleWorkoutView: some View {
        VStack(spacing: 0) {
            // 상단 바: 목표 페이스 + 세트 정보 - 개선된 버전
            HStack(spacing: 8) {
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color(intervalManager.currentPhase.color))
                        .frame(width: 8, height: 8)
                        .animation(.easeInOut, value: intervalManager.currentPhase)

                    Text(intervalManager.currentPhase.rawValue)
                        .font(.system(size: 15, weight: .bold))
                        .foregroundColor(Color(intervalManager.currentPhase.color))
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("현재 단계: \(intervalManager.currentPhase.rawValue)")

                Text(intervalManager.targetPace.toPaceString())
                    .font(.system(size: 17, weight: .bold, design: .rounded))
                    .foregroundColor(Color(intervalManager.currentPhase.color))
                    .contentTransition(.numericText())
                    .accessibilityLabel("목표 페이스 \(intervalManager.targetPace.toPaceString())")

                Spacer()

                Text("세트 \(intervalManager.currentSet)/\(config.totalSets)")
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundColor(.orange)
                    .contentTransition(.numericText())
                    .accessibilityLabel("현재 \(intervalManager.currentSet)세트, 총 \(config.totalSets)세트")
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .background(
                Color.gray.opacity(0.2)
                    .overlay(
                        LinearGradient(
                            colors: [
                                Color(intervalManager.currentPhase.color).opacity(0.15),
                                Color.clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
            )
            .animation(.easeInOut(duration: 0.3), value: intervalManager.currentPhase)

            Divider()

            // 2x2 데이터 그리드 - 개선된 버전
            VStack(spacing: 0) {
                // 상단 행: 거리 + 시간
                HStack(spacing: 0) {
                    EnhancedGarminDataField(
                        label: "거리",
                        value: intervalManager.distance.toDistanceString(),
                        unit: "km",
                        color: .blue
                    )

                    Divider()

                    EnhancedGarminDataField(
                        label: "시간",
                        value: intervalManager.duration.toTimeString(includeHours: false),
                        unit: "",
                        color: .white
                    )
                }
                .frame(height: 75)

                Divider()

                // 하단 행: 순간페이스 + 평균페이스
                HStack(spacing: 0) {
                    EnhancedGarminDataField(
                        label: "순간 페이스",
                        value: intervalManager.currentPace.toPaceString(),
                        unit: "",
                        color: .green
                    )

                    Divider()

                    EnhancedGarminDataField(
                        label: "평균 페이스",
                        value: intervalManager.averagePace.toPaceString(),
                        unit: "",
                        color: .white
                    )
                }
                .frame(height: 75)
            }

            Divider()

            // 심박수 + Zone 바 - 개선된 버전
            VStack(spacing: 8) {
                HStack(spacing: 8) {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 16))
                        .foregroundColor(.red)
                        .symbolEffect(.pulse, options: .repeating, value: intervalManager.heartRate)

                    Text(intervalManager.heartRate.toHeartRateString())
                        .font(.system(size: 26, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                        .contentTransition(.numericText())

                    Text("bpm")
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
                .accessibilityElement(children: .combine)
                .accessibilityLabel("심박수 \(intervalManager.heartRate.toHeartRateString()) BPM")

                HeartRateZoneBar(currentHeartRate: intervalManager.heartRate)
                    .frame(height: 14)
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 12)

            Divider()

            // 컨트롤 버튼 - 더 크고 접근하기 쉽게
            controlButtons
        }
    }

    // MARK: - Control Buttons
    private var controlButtons: some View {
        HStack(spacing: 14) {
            if intervalManager.isRunning {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        intervalManager.recordLap()
                        HapticHelper.success()
                    }
                } label: {
                    VStack(spacing: 4) {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 20, weight: .semibold))
                        Text("랩")
                            .font(.system(size: 10, weight: .semibold))
                    }
                    .frame(width: 52, height: 52)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
                .accessibilityLabel("랩 기록")
                .transition(.scale.combined(with: .opacity))
            }

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    if intervalManager.isRunning {
                        intervalManager.pauseWorkout()
                        HapticHelper.click()
                    } else {
                        intervalManager.resumeWorkout()
                        HapticHelper.start()
                    }
                }
            } label: {
                Image(systemName: intervalManager.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 52, height: 52)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.borderedProminent)
            .tint(intervalManager.isRunning ? .yellow : .green)
            .accessibilityLabel(intervalManager.isRunning ? "일시 정지" : "재개")

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    intervalManager.endWorkout()
                    HapticHelper.stop()
                    showingSummary = true
                }
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 20, weight: .bold))
                    .frame(width: 52, height: 52)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
            .accessibilityLabel("운동 종료")
        }
        .padding(.vertical, 12)
        .padding(.horizontal, 8)
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: intervalManager.isRunning)
    }
}

// MARK: - Enhanced Garmin Data Field
struct EnhancedGarminDataField: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 6) {
            Text(label)
                .font(.system(size: 11, weight: .semibold))
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            HStack(alignment: .firstTextBaseline, spacing: 3) {
                Text(value)
                    .font(.system(size: 34, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.6)
                    .lineLimit(1)
                    .contentTransition(.numericText())

                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(label) \(value) \(unit)")
    }
}

// MARK: - Legacy Garmin Data Field (for compatibility)
struct GarminDataField: View {
    let label: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        VStack(spacing: 4) {
            Text(label)
                .font(.system(size: 10, weight: .medium))
                .foregroundColor(.secondary)
                .textCase(.uppercase)

            HStack(alignment: .firstTextBaseline, spacing: 2) {
                Text(value)
                    .font(.system(size: 32, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                    .minimumScaleFactor(0.5)
                    .lineLimit(1)

                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 12, weight: .medium))
                        .foregroundColor(.secondary)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

#Preview {
    NavigationStack {
        IntervalRunningView(
            config: IntervalConfig.defaultTrack,
            isTrack: true
        )
    }
}
