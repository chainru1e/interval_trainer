//
//  WorkoutSummaryView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct WorkoutSummaryView: View {
    let workoutData: WorkoutData
    var onDismiss: (() -> Void)? = nil

    @State private var isSaving = false
    @State private var saveStatusMessage: String?
    @State private var saveStatusColor: Color = WatchTheme.Colors.neonGreen

    var body: some View {
        ZStack {
            WatchTheme.Colors.background.ignoresSafeArea()

            ScrollView {
                VStack(spacing: WatchTheme.Layout.spacingXXL) {
                    // 제목
                    Text("운동 완료!")
                        .font(WatchTheme.Fonts.title(WatchTheme.FontSize.summaryTitle))
                        .foregroundColor(WatchTheme.Colors.neonGreen)
                        .shadow(color: WatchTheme.Colors.neonGreen.opacity(0.4), radius: 8)

                    Divider().background(WatchTheme.Colors.surfaceLight)

                    // 메인 통계
                    VStack(spacing: WatchTheme.Layout.spacingXL) {
                        SummaryMetric(
                            icon: "figure.run",
                            title: "거리",
                            value: workoutData.totalDistance.toDistanceString(),
                            unit: "km",
                            color: WatchTheme.Colors.neonCyan
                        )

                        SummaryMetric(
                            icon: "clock.fill",
                            title: "시간",
                            value: workoutData.totalDuration.toTimeString(),
                            unit: "",
                            color: WatchTheme.Colors.textPrimary
                        )

                        SummaryMetric(
                            icon: "speedometer",
                            title: "평균 페이스",
                            value: workoutData.averagePace.toPaceString(),
                            unit: "",
                            color: WatchTheme.Colors.neonGreen
                        )

                        Divider().background(WatchTheme.Colors.surfaceLight)

                        SummaryMetric(
                            icon: "heart.fill",
                            title: "평균 심박수",
                            value: "\(workoutData.averageHeartRate)",
                            unit: "bpm",
                            color: WatchTheme.Colors.neonRed
                        )

                        SummaryMetric(
                            icon: "flame.fill",
                            title: "칼로리",
                            value: String(format: "%.0f", workoutData.totalCalories),
                            unit: "kcal",
                            color: WatchTheme.Colors.neonOrange
                        )

                        if !workoutData.laps.isEmpty {
                            SummaryMetric(
                                icon: "flag.fill",
                                title: "랩",
                                value: "\(workoutData.laps.count)",
                                unit: "개",
                                color: WatchTheme.Colors.neonPurple
                            )
                        }
                    }

                    // 인터벌 정보
                    if let config = workoutData.intervalConfig {
                        Divider().background(WatchTheme.Colors.surfaceLight)

                        VStack(spacing: WatchTheme.Layout.spacingL) {
                            Text("인터벌 정보")
                                .font(WatchTheme.Fonts.subtitle())
                                .foregroundColor(WatchTheme.Colors.textSecondary)

                            HStack {
                                Text("목표 세트")
                                    .font(WatchTheme.Fonts.caption())
                                    .foregroundColor(WatchTheme.Colors.textSecondary)
                                Spacer()
                                Text("\(config.totalSets)회")
                                    .font(WatchTheme.Fonts.subtitle())
                                    .foregroundColor(WatchTheme.Colors.neonOrange)
                            }

                            HStack {
                                Text("랩 거리")
                                    .font(WatchTheme.Fonts.caption())
                                    .foregroundColor(WatchTheme.Colors.textSecondary)
                                Spacer()
                                Text("\(config.lapDistance)m")
                                    .font(WatchTheme.Fonts.subtitle())
                                    .foregroundColor(WatchTheme.Colors.textPrimary)
                            }

                            Divider()
                                .background(WatchTheme.Colors.surfaceLight)
                                .padding(.vertical, WatchTheme.Layout.spacingS)

                            HStack {
                                Text("질주 목표 페이스")
                                    .font(WatchTheme.Fonts.caption())
                                    .foregroundColor(WatchTheme.Colors.textSecondary)
                                Spacer()
                                Text(config.sprintPace.toPaceString())
                                    .font(WatchTheme.Fonts.subtitle())
                                    .foregroundColor(WatchTheme.Colors.neonRed)
                            }

                            HStack {
                                Text("회복 목표 페이스")
                                    .font(WatchTheme.Fonts.caption())
                                    .foregroundColor(WatchTheme.Colors.textSecondary)
                                Spacer()
                                Text(config.recoveryPace.toPaceString())
                                    .font(WatchTheme.Fonts.subtitle())
                                    .foregroundColor(WatchTheme.Colors.neonCyan)
                            }
                        }
                        .padding()
                        .watchGlass(cornerRadius: WatchTheme.Radius.medium)
                    }

                    // 랩 상세 정보
                    if let _ = workoutData.intervalConfig, !workoutData.laps.isEmpty {
                        Divider().background(WatchTheme.Colors.surfaceLight)

                        VStack(spacing: WatchTheme.Layout.spacingL) {
                            Text("랩 기록")
                                .font(WatchTheme.Fonts.subtitle())
                                .foregroundColor(WatchTheme.Colors.textSecondary)

                            ScrollView {
                                VStack(spacing: WatchTheme.Layout.spacingM) {
                                    ForEach(workoutData.laps) { lap in
                                        LapRow(lap: lap)
                                    }
                                }
                            }
                            .frame(maxHeight: WatchTheme.Layout.summaryMaxHeight)
                        }
                    }

                    // 저장 상태 메시지
                    if let message = saveStatusMessage {
                        Text(message)
                            .font(WatchTheme.Fonts.caption())
                            .foregroundColor(saveStatusColor)
                            .multilineTextAlignment(.center)
                    }

                    // 완료 버튼
                    Button {
                        HapticHelper.click()
                        Task {
                            await saveAndDismiss()
                        }
                    } label: {
                        if isSaving {
                            ProgressView()
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, WatchTheme.Layout.paddingV)
                        } else {
                            Text("완료")
                                .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.summaryButton))
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, WatchTheme.Layout.paddingV)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(WatchTheme.Colors.neonGreen)
                    .padding(.top, WatchTheme.Layout.spacingXL)
                    .disabled(isSaving)
                }
                .padding()
            }
        }
        .navigationTitle("운동 요약")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .interactiveDismissDisabled(true)
    }

    // MARK: - 운동 데이터 저장 후 dismiss
    private func saveAndDismiss() async {
        guard !isSaving else { return }
        isSaving = true

        guard TokenManager.shared.isAuthenticated else {
            PendingWorkoutQueue.shared.enqueue(workoutData)
            isSaving = false
            onDismiss?()
            return
        }

        let requestDTO = workoutData.toRequestDTO()

        do {
            let _: WorkoutResponseDTO = try await APIClient.shared.request(
                WorkoutEndpoint.create(requestDTO),
                responseType: WorkoutResponseDTO.self
            )
            HapticHelper.success()
            saveStatusMessage = "저장 완료"
            saveStatusColor = WatchTheme.Colors.neonGreen

            try? await Task.sleep(nanoseconds: 500_000_000)
            onDismiss?()
        } catch {
            PendingWorkoutQueue.shared.enqueue(workoutData)
            HapticHelper.notification()
            saveStatusMessage = "오프라인 저장됨"
            saveStatusColor = WatchTheme.Colors.neonYellow

            try? await Task.sleep(nanoseconds: 1_000_000_000)
            onDismiss?()
        }

        isSaving = false
    }
}

// MARK: - Summary Metric Component
struct SummaryMetric: View {
    let icon: String
    let title: String
    let value: String
    let unit: String
    let color: Color

    var body: some View {
        HStack(spacing: WatchTheme.Layout.spacingL) {
            Image(systemName: icon)
                .font(WatchTheme.Fonts.title(WatchTheme.FontSize.permissionRowIcon))
                .foregroundColor(color)
                .shadow(color: color.opacity(0.4), radius: 3)
                .frame(width: WatchTheme.Layout.iconMedium)

            Text(title)
                .font(WatchTheme.Fonts.body())
                .foregroundColor(WatchTheme.Colors.textSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)

            HStack(spacing: WatchTheme.Layout.spacingS) {
                Text(value)
                    .font(WatchTheme.Fonts.subtitle(WatchTheme.FontSize.summaryButton))
                    .foregroundColor(color)

                if !unit.isEmpty {
                    Text(unit)
                        .font(WatchTheme.Fonts.caption())
                        .foregroundColor(WatchTheme.Colors.textSecondary)
                }
            }
        }
    }
}

// MARK: - Lap Row
struct LapRow: View {
    let lap: Lap

    var body: some View {
        HStack {
            Text("#\(lap.number)")
                .font(WatchTheme.Fonts.body(WatchTheme.FontSize.lapBody))
                .foregroundColor(WatchTheme.Colors.neonOrange)
                .frame(width: WatchTheme.Layout.lapRowWidth, alignment: .leading)

            if let lapType = lap.lapType {
                Text(lapType.rawValue)
                    .font(WatchTheme.Fonts.caption())
                    .foregroundColor(lapType == .sprint ? WatchTheme.Colors.neonRed : WatchTheme.Colors.neonCyan)
                    .padding(.horizontal, WatchTheme.Layout.scaled(6))
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill((lapType == .sprint ? WatchTheme.Colors.neonRed : WatchTheme.Colors.neonCyan).opacity(0.15))
                    )
            }

            Spacer()

            Text(lap.duration.toTimeString(includeHours: false))
                .font(WatchTheme.Fonts.body(WatchTheme.FontSize.lapBody))
                .foregroundColor(WatchTheme.Colors.textPrimary)

            Text(lap.averagePace.toPaceString())
                .font(WatchTheme.Fonts.body(WatchTheme.FontSize.lapBody))
                .foregroundColor(WatchTheme.Colors.neonGreen)
        }
        .padding(.vertical, WatchTheme.Layout.spacingS)
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        WorkoutSummaryView(
            workoutData: WorkoutData(
                type: .intervalTrack,
                startDate: Date().addingTimeInterval(-1800),
                endDate: Date(),
                totalDistance: 5600,
                totalDuration: 1800,
                averagePace: 5.35,
                averageHeartRate: 155,
                totalCalories: 380,
                laps: [
                    Lap(number: 1, distance: 400, duration: 108, averagePace: 4.5, averageHeartRate: 165, lapType: .sprint),
                    Lap(number: 2, distance: 400, duration: 144, averagePace: 6.0, averageHeartRate: 140, lapType: .recovery),
                    Lap(number: 3, distance: 400, duration: 110, averagePace: 4.6, averageHeartRate: 168, lapType: .sprint)
                ],
                intervalConfig: IntervalConfig.defaultConfig
            )
        )
    }
}
