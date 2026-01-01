//
//  IntervalWorkoutManager.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import Foundation
import HealthKit
import Combine

// MARK: - Interval Phase (수동 전환)
enum IntervalPhase: String, Codable {
    case sprint = "질주"
    case recovery = "회복"
    
    var color: String {
        switch self {
        case .sprint:
            return "red"
        case .recovery:
            return "blue"
        }
    }
}

class IntervalWorkoutManager: WorkoutManager {
    
    // MARK: - Published Properties
    @Published var currentSet: Int = 0
    @Published var currentPhase: IntervalPhase = .sprint
    @Published var targetPace: Double = 0.0  // 현재 목표 페이스
    
    // MARK: - Configuration
    let config: IntervalConfig
    private let workoutType: WorkoutType
    
    // MARK: - Lap Tracking
    private var currentPhaseDistance: Double = 0.0  // 현재 페이즈 시작 이후 거리
    
    // MARK: - Initialization
    init(config: IntervalConfig, type: WorkoutType) {
        self.config = config
        self.workoutType = type
        self.targetPace = config.sprintPace  // 처음엔 질주 페이스
        super.init()
    }
    
    // MARK: - Start Workout
    override func startWorkout(type: WorkoutType) {
        super.startWorkout(type: type)
        
        // 초기화
        currentSet = 1
        currentPhase = .sprint
        targetPace = config.sprintPace
        currentPhaseDistance = 0.0
    }
    
    // MARK: - Record Lap (수동)
    override func recordLap() {
        // 랩 데이터 생성
        let lapDistance = distance - (laps.last?.distance ?? 0)
        let lapTime = currentLapTime
        let lapPace = lapTime > 0 ? (lapTime / 60) / (lapDistance / 1000) : 0
        
        let lapType: LapType = currentPhase == .sprint ? .sprint : .recovery
        
        let lap = Lap(
            number: laps.count + 1,
            distance: lapDistance,
            duration: lapTime,
            averagePace: lapPace,
            averageHeartRate: Int(heartRate),
            timestamp: Date(),
            lapType: lapType
        )
        
        laps.append(lap)
        
        // 페이즈 자동 전환
        togglePhase()
    }
    
    // MARK: - Toggle Phase (질주 ↔ 회복)
    private func togglePhase() {
        if currentPhase == .sprint {
            // 질주 → 회복
            currentPhase = .recovery
            targetPace = config.recoveryPace
        } else {
            // 회복 → 질주 (다음 세트)
            currentPhase = .sprint
            targetPace = config.sprintPace
            currentSet += 1
        }
        
        currentPhaseDistance = 0.0
        
        // 햅틱 피드백
        HapticHelper.notification()
        
        print("Phase changed to: \(currentPhase.rawValue), Set: \(currentSet)")
    }
    
    // MARK: - Get Workout Data
    override func getWorkoutData() -> WorkoutData {
        return WorkoutData(
            type: workoutType,
            startDate: super.getWorkoutData().startDate,
            endDate: Date(),
            totalDistance: distance,
            totalDuration: duration,
            averagePace: averagePace,
            averageHeartRate: Int(heartRate),
            totalCalories: calories,
            laps: laps,
            intervalConfig: config
        )
    }
}
