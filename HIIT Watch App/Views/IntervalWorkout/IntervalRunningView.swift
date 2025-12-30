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
            } else {
                garminStyleWorkoutView
            }
        }
        .navigationTitle(isTrack ? "트랙 인터벌" : "야외 인터벌")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(intervalManager.isRunning)
        .sheet(isPresented: $showingSummary) {
            WorkoutSummaryView(workoutData: intervalManager.getWorkoutData())
                .onDisappear {
                    dismiss()
                }
        }
    }
    
    // MARK: - Start View
    private var startView: some View {
        VStack(spacing: 20) {
            Spacer()
            
            Image(systemName: isTrack ? "repeat.circle.fill" : "bolt.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.orange)
            
            Text(isTrack ? "트랙 인터벌" : "야외 인터벌")
                .font(.system(size: 20, weight: .bold))
            
            VStack(spacing: 8) {
                Text("\(config.totalSets)세트 × \(isTrack ? "400m" : "1km")")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundColor(.orange)
                
                HStack(spacing: 16) {
                    HStack(spacing: 4) {
                        Text("질주")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        Text(config.sprintPace.toPaceString())
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.red)
                    }
                    
                    HStack(spacing: 4) {
                        Text("회복")
                            .font(.system(size: 12))
                            .foregroundColor(.secondary)
                        Text(config.recoveryPace.toPaceString())
                            .font(.system(size: 14, weight: .bold))
                            .foregroundColor(.blue)
                    }
                }
            }
            
            Text("랩 버튼으로 \(isTrack ? "400m" : "1km") 완주 기록")
                .font(.system(size: 12))
                .foregroundColor(.secondary)
            
            Spacer()
            
            Button {
                intervalManager.startWorkout(type: isTrack ? .intervalTrack : .intervalOutdoor)
                HapticHelper.start()
            } label: {
                Text("시작하기")
                    .font(.system(size: 18, weight: .bold))
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 25)
                            .fill(Color.orange)
                    )
            }
            .buttonStyle(.plain)
            .padding(.horizontal)
            .padding(.bottom, 20)
        }
    }
    
    // MARK: - Garmin Style + Interval Info
    private var garminStyleWorkoutView: some View {
        VStack(spacing: 0) {
            // 상단 바: 목표 페이스 + 세트 정보
            HStack {
                Text(intervalManager.currentPhase.rawValue)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundColor(Color(intervalManager.currentPhase.color))
                
                Text(intervalManager.targetPace.toPaceString())
                    .font(.system(size: 16, weight: .bold, design: .rounded))
                    .foregroundColor(Color(intervalManager.currentPhase.color))
                
                Spacer()
                
                Text("세트 \(intervalManager.currentSet)/\(config.totalSets)")
                    .font(.system(size: 14, weight: .semibold))
                    .foregroundColor(.orange)
            }
            .padding(.horizontal, 12)
            .padding(.vertical, 8)
            .background(Color.gray.opacity(0.15))
            
            Divider()
            
            // 2x2 데이터 그리드
            VStack(spacing: 0) {
                // 상단 행: 거리 + 시간
                HStack(spacing: 0) {
                    GarminDataField(
                        label: "거리",
                        value: intervalManager.distance.toDistanceString(),
                        unit: "km",
                        color: .blue
                    )
                    
                    Divider()
                    
                    GarminDataField(
                        label: "시간",
                        value: intervalManager.duration.toTimeString(includeHours: false),
                        unit: "",
                        color: .white
                    )
                }
                .frame(height: 70)
                
                Divider()
                
                // 하단 행: 순간페이스 + 평균페이스
                HStack(spacing: 0) {
                    GarminDataField(
                        label: "순간 페이스",
                        value: intervalManager.currentPace.toPaceString(),
                        unit: "",
                        color: .green
                    )
                    
                    Divider()
                    
                    GarminDataField(
                        label: "평균 페이스",
                        value: intervalManager.averagePace.toPaceString(),
                        unit: "",
                        color: .white
                    )
                }
                .frame(height: 70)
            }
            
            Divider()
            
            // 심박수 + Zone 바
            VStack(spacing: 6) {
                HStack {
                    Image(systemName: "heart.fill")
                        .font(.system(size: 14))
                        .foregroundColor(.red)
                    
                    Text(intervalManager.heartRate.toHeartRateString())
                        .font(.system(size: 22, weight: .bold, design: .rounded))
                        .foregroundColor(.red)
                    
                    Text("bpm")
                        .font(.system(size: 12))
                        .foregroundColor(.secondary)
                }
                
                HeartRateZoneBar(currentHeartRate: intervalManager.heartRate)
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
        HStack(spacing: 12) {
            if intervalManager.isRunning {
                Button {
                    intervalManager.recordLap()
                    HapticHelper.success()
                } label: {
                    VStack(spacing: 2) {
                        Image(systemName: "flag.fill")
                            .font(.system(size: 18))
                        Text("랩")
                            .font(.system(size: 9))
                    }
                    .frame(width: 44, height: 44)
                }
                .buttonStyle(.borderedProminent)
                .tint(.orange)
            }
            
            Button {
                if intervalManager.isRunning {
                    intervalManager.pauseWorkout()
                    HapticHelper.click()
                } else {
                    intervalManager.resumeWorkout()
                    HapticHelper.start()
                }
            } label: {
                Image(systemName: intervalManager.isRunning ? "pause.fill" : "play.fill")
                    .font(.system(size: 18))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(intervalManager.isRunning ? .yellow : .green)
            
            Button {
                intervalManager.endWorkout()
                HapticHelper.stop()
                showingSummary = true
            } label: {
                Image(systemName: "xmark")
                    .font(.system(size: 18))
                    .frame(width: 44, height: 44)
            }
            .buttonStyle(.borderedProminent)
            .tint(.red)
        }
        .padding(.vertical, 10)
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
