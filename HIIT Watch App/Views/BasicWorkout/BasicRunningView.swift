//
//  BasicRunningView.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import SwiftUI

struct BasicRunningView: View {
    @StateObject private var workoutManager = WorkoutManager()
    @Environment(\.dismiss) private var dismiss
    @State private var showingSummary = false
    
    var body: some View {
        VStack(spacing: 0) {
            if !workoutManager.isRunning && workoutManager.duration == 0 {
                startView
            } else {
                garminStyleWorkoutView
            }
        }
        .navigationTitle("야외 러닝")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(workoutManager.isRunning)
        .sheet(isPresented: $showingSummary) {
            WorkoutSummaryView(workoutData: workoutManager.getWorkoutData())
                .onDisappear {
                    dismiss()
                }
        }
    }
    
    // MARK: - Start View
    private var startView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: "figure.run")
                .font(.system(size: 60))
                .foregroundColor(.blue)
            
            Text("야외 러닝")
                .font(.system(size: 20, weight: .bold))
            
            Text("GPS로 거리와 페이스를 측정합니다")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            
            Spacer()
            
            Button {
                workoutManager.startWorkout(type: .basic)
                HapticHelper.start()
            } label: {
                Text("시작하기")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.blue)
                    )
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Garmin Style 2x2 Grid
    private var garminStyleWorkoutView: some View {
        VStack(spacing: 0) {
            // 2x2 데이터 그리드
            VStack(spacing: 0) {
                // 상단 행: 거리 + 시간
                HStack(spacing: 0) {
                    GarminDataField(
                        label: "거리",
                        value: workoutManager.distance.toDistanceString(),
                        unit: "km",
                        color: .blue
                    )
                    
                    Divider()
                    
                    GarminDataField(
                        label: "시간",
                        value: workoutManager.duration.toTimeString(includeHours: false),
                        unit: "",
                        color: .white
                    )
                }
                .frame(height: 75)
                
                Divider()
                
                // 하단 행: 순간페이스 + 평균페이스
                HStack(spacing: 0) {
                    GarminDataField(
                        label: "순간 페이스",
                        value: workoutManager.currentPace.toPaceString(),
                        unit: "",
                        color: .green
                    )
                    
                    Divider()
                    
                    GarminDataField(
                        label: "평균 페이스",
                        value: workoutManager.averagePace.toPaceString(),
                        unit: "",
                        color: .white
                    )
                }
                .frame(height: 75)
            }
            
            Divider()
            
            // 심박수 + Zone 바
            VStack(spacing: 6) {
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                    
                    Text(workoutManager.heartRate.toHeartRateString())
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                    
                    Text("bpm")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                HeartRateZoneBar(currentHeartRate: workoutManager.heartRate)
                    .frame(height: 12)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 10)
            
            Divider()
            
            // 컨트롤 버튼
            controlButtons
        }
    }
    
    // MARK: - Control Buttons
    private var controlButtons: some View {
        HStack(spacing: 14) {
            if workoutManager.isRunning {
                Button {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        workoutManager.recordLap()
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
                .tint(.purple)
                .accessibilityLabel("랩 기록")
                .transition(.scale.combined(with: .opacity))
            }

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    if workoutManager.isRunning {
                        workoutManager.pauseWorkout()
                        HapticHelper.click()
                    } else {
                        workoutManager.resumeWorkout()
                        HapticHelper.start()
                    }
                }
            } label: {
                Image(systemName: workoutManager.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 22, weight: .semibold))
                    .frame(width: 52, height: 52)
                    .contentTransition(.symbolEffect(.replace))
            }
            .buttonStyle(.borderedProminent)
            .tint(workoutManager.isRunning ? .yellow : .green)
            .accessibilityLabel(workoutManager.isRunning ? "일시 정지" : "재개")

            Button {
                withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                    workoutManager.endWorkout()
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
        .animation(.spring(response: 0.3, dampingFraction: 0.7), value: workoutManager.isRunning)
    }
}

// MARK: - Garmin Data Field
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
        BasicRunningView()
    }
}
