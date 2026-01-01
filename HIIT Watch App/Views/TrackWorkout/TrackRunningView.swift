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
    
    var body: some View {
        VStack(spacing: 0) {
            // 메트릭 영역
            ScrollView {
                VStack(spacing: 16) {
                    // 현재 랩 정보
                    if workoutManager.laps.count > 0 {
                        VStack(spacing: 4) {
                            Text("랩 \(workoutManager.laps.count)")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.secondary)
                            
                            Text(workoutManager.currentLapTime.toTimeString(includeHours: false))
                                .font(.system(size: 48, weight: .bold, design: .rounded))
                                .foregroundColor(.purple)
                        }
                        .padding(.vertical, 8)
                        
                        Divider()
                    }
                    
                    // 총 시간
                    MetricView(
                        title: "총 시간",
                        value: workoutManager.duration.toTimeString(includeHours: false),
                        color: .white
                    )
                    
                    // 총 거리
                    MetricView(
                        title: "총 거리",
                        value: workoutManager.distance.toDistanceString(),
                        unit: "km",
                        color: .blue
                    )
                    
                    Divider()
                    
                    // 현재 페이스
                    MetricView(
                        title: "페이스",
                        value: workoutManager.currentPace.toPaceString(),
                        color: .green
                    )
                    
                    // 심박수
                    MetricView(
                        title: "심박수",
                        value: workoutManager.heartRate.toHeartRateString(),
                        unit: "bpm",
                        color: .red
                    )
                    
                    // 랩 수
                    MetricView(
                        title: "완료 랩",
                        value: "\(workoutManager.laps.count)",
                        color: .purple
                    )
                }
                .padding(.vertical, 12)
            }
            
            Divider()
            
            // 컨트롤 버튼
            HStack(spacing: 16) {
                if !workoutManager.isRunning && workoutManager.duration == 0 {
                    // 시작 버튼
                    Button {
                        workoutManager.startWorkout(type: .track)
                        HapticHelper.start()
                    } label: {
                        Label("시작", systemImage: "play.fill")
                            .font(.system(size: 14, weight: .semibold))
                    }
                    .tint(.purple)
                    .buttonStyle(.borderedProminent)
                    
                } else {
                    // 랩 기록 버튼 (운동 중일 때만)
                    if workoutManager.isRunning {
                        Button {
                            workoutManager.recordLap()
                            HapticHelper.success()
                        } label: {
                            Image(systemName: "flag.fill")
                                .font(.title3)
                        }
                        .tint(.purple)
                        .buttonStyle(.borderedProminent)
                    }
                    
                    // 일시정지/재개 버튼
                    Button {
                        if workoutManager.isRunning {
                            workoutManager.pauseWorkout()
                            HapticHelper.click()
                        } else {
                            workoutManager.resumeWorkout()
                            HapticHelper.start()
                        }
                    } label: {
                        Image(systemName: workoutManager.isRunning ? "pause.fill" : "play.fill")
                            .font(.title3)
                    }
                    .tint(workoutManager.isRunning ? .yellow : .green)
                    .buttonStyle(.borderedProminent)
                    
                    // 종료 버튼
                    Button {
                        workoutManager.endWorkout()
                        HapticHelper.stop()
                        showingSummary = true
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                    }
                    .tint(.red)
                    .buttonStyle(.borderedProminent)
                }
            }
            .padding(.vertical, 12)
        }
        .navigationTitle("트랙 러닝")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingSummary) {
            WorkoutSummaryView(workoutData: workoutManager.getWorkoutData())
                .onDisappear {
                    dismiss()
                }
        }
    }
}

// MARK: - Preview
#Preview {
    NavigationStack {
        TrackRunningView()
    }
}
