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

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 제목
                Text("운동 완료!")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.green)
                
                Divider()
                
                // 메인 통계
                VStack(spacing: 16) {
                    // 총 거리
                    SummaryMetric(
                        icon: "figure.run",
                        title: "거리",
                        value: workoutData.totalDistance.toDistanceString(),
                        unit: "km",
                        color: .blue
                    )
                    
                    // 총 시간
                    SummaryMetric(
                        icon: "clock.fill",
                        title: "시간",
                        value: workoutData.totalDuration.toTimeString(),
                        unit: "",
                        color: .white
                    )
                    
                    // 평균 페이스
                    SummaryMetric(
                        icon: "speedometer",
                        title: "평균 페이스",
                        value: workoutData.averagePace.toPaceString(),
                        unit: "",
                        color: .green
                    )
                    
                    Divider()
                    
                    // 심박수
                    SummaryMetric(
                        icon: "heart.fill",
                        title: "평균 심박수",
                        value: "\(workoutData.averageHeartRate)",
                        unit: "bpm",
                        color: .red
                    )
                    
                    // 칼로리
                    SummaryMetric(
                        icon: "flame.fill",
                        title: "칼로리",
                        value: String(format: "%.0f", workoutData.totalCalories),
                        unit: "kcal",
                        color: .orange
                    )
                    
                    // 랩 수 (있을 경우)
                    if !workoutData.laps.isEmpty {
                        SummaryMetric(
                            icon: "flag.fill",
                            title: "랩",
                            value: "\(workoutData.laps.count)",
                            unit: "개",
                            color: .purple
                        )
                    }
                }
                
                // 인터벌 정보 (인터벌 운동인 경우)
                if let config = workoutData.intervalConfig {
                    Divider()
                    
                    VStack(spacing: 12) {
                        Text("인터벌 정보")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                        
                        HStack {
                            Text("목표 세트")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(config.totalSets)회")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.orange)
                        }
                        
                        HStack {
                            Text("랩 거리")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text("\(config.lapDistance)m")
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.white)
                        }
                        
                        Divider()
                            .padding(.vertical, 4)
                        
                        HStack {
                            Text("질주 목표 페이스")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(config.sprintPace.toPaceString())
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.red)
                        }
                        
                        HStack {
                            Text("회복 목표 페이스")
                                .font(.system(size: 12))
                                .foregroundColor(.secondary)
                            Spacer()
                            Text(config.recoveryPace.toPaceString())
                                .font(.system(size: 14, weight: .bold))
                                .foregroundColor(.blue)
                        }
                    }
                    .padding()
                    .background(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.gray.opacity(0.15))
                    )
                }
                
                // 랩 상세 정보 (인터벌인 경우)
                if let config = workoutData.intervalConfig, !workoutData.laps.isEmpty {
                    Divider()
                    
                    VStack(spacing: 12) {
                        Text("랩 기록")
                            .font(.system(size: 14, weight: .semibold))
                            .foregroundColor(.secondary)
                        
                        ScrollView {
                            VStack(spacing: 8) {
                                ForEach(workoutData.laps) { lap in
                                    LapRow(lap: lap)
                                }
                            }
                        }
                        .frame(maxHeight: 150)
                    }
                }
                
                // 완료 버튼
                Button {
                    HapticHelper.click()
                    onDismiss?()
                } label: {
                    Text("완료")
                        .font(.system(size: 18, weight: .bold))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 14)
                }
                .buttonStyle(.borderedProminent)
                .tint(.green)
                .padding(.top, 16)
            }
            .padding()
        }
        .navigationTitle("운동 요약")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .interactiveDismissDisabled(true)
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
        HStack(spacing: 12) {
            // 아이콘
            Image(systemName: icon)
                .font(.system(size: 20, weight: .semibold))
                .foregroundColor(color)
                .frame(width: 28)
            
            // 제목
            Text(title)
                .font(.system(size: 14))
                .foregroundColor(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            
            // 값 + 단위
            HStack(spacing: 4) {
                Text(value)
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundColor(color)
                
                if !unit.isEmpty {
                    Text(unit)
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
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
            // 랩 번호
            Text("#\(lap.number)")
                .font(.system(size: 12, weight: .bold))
                .foregroundColor(.orange)
                .frame(width: 30, alignment: .leading)
            
            // 랩 타입 (질주/회복)
            if let lapType = lap.lapType {
                Text(lapType.rawValue)
                    .font(.system(size: 10))
                    .foregroundColor(lapType.color)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(
                        Capsule()
                            .fill(lapType.color.opacity(0.2))
                    )
            }
            
            Spacer()
            
            // 랩 시간
            Text(lap.duration.toTimeString(includeHours: false))
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.white)
            
            // 랩 페이스
            Text(lap.averagePace.toPaceString())
                .font(.system(size: 12, weight: .semibold))
                .foregroundColor(.green)
        }
        .padding(.vertical, 4)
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
