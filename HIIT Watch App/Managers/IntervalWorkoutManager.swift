//
//  IntervalWorkoutManager.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//

import Foundation
import HealthKit
import Combine
import SwiftUI

// MARK: - Interval Phase (수동 전환)
enum IntervalPhase: String, Codable {
    case sprint = "질주"
    case recovery = "회복"

    var color: Color {
        switch self {
        case .sprint:
            return .red
        case .recovery:
            return .blue
        }
    }
}

class IntervalWorkoutManager: WorkoutManager {

    // MARK: - Published Properties
    @Published var currentSet: Int = 0
    @Published var currentPhase: IntervalPhase = .sprint
    @Published var targetPace: Double = 0.0       // 현재 목표 페이스 (분/km)
    @Published var isPaceAlert: Bool = false       // 페이스 이탈 상태
    @Published var paceAlertMessage: String = ""   // "너무 빠름" / "너무 느림"

    // MARK: - Configuration
    let config: IntervalConfig
    private let workoutType: WorkoutType

    // MARK: - Lap Tracking
    private var currentPhaseDistance: Double = 0.0
    private var lastLapEndDistance: Double = 0.0

    // 현재 랩 거리 (마지막 랩 이후 달린 거리)
    var currentLapDistance: Double {
        return distance - lastLapEndDistance
    }

    // 목표 대비 현재 페이스 차이 (초 단위, 양수 = 느림, 음수 = 빠름)
    var paceDifferenceSeconds: Int {
        guard currentPace > 0, currentPace.isFinite else { return 0 }
        let currentPaceSeconds = Int(currentPace * 60)
        let targetPaceSeconds = currentPhase == .sprint ? config.sprintPaceSeconds : config.recoveryPaceSeconds
        return currentPaceSeconds - targetPaceSeconds
    }

    // 완료된 스프린트 랩 개수 (회복 랩 제외)
    var completedSprintLaps: Int {
        return laps.filter { $0.lapType == .sprint }.count
    }

    // MARK: - Pace Alert
    private var lastAlertTime: Date = .distantPast
    private let alertCooldown: TimeInterval = 3.0  // 알람 간격 최소 3초

    // MARK: - Initialization
    init(config: IntervalConfig, type: WorkoutType) {
        self.config = config
        self.workoutType = type
        self.targetPace = config.sprintPace
        super.init()
    }

    // MARK: - Start Workout
    override func startWorkout(type: WorkoutType) {
        super.startWorkout(type: type)

        currentSet = 1
        currentPhase = .sprint
        targetPace = config.sprintPace
        currentPhaseDistance = 0.0
        lastLapEndDistance = 0.0
        isPaceAlert = false
        paceAlertMessage = ""
    }

    // MARK: - Lap Preview (확인 전 미리보기 데이터)
    func previewLap() -> Lap {
        let lapDistance = distance - (laps.last?.distance ?? 0)
        let lapTime = currentLapTime
        let lapPace = lapTime > 0 ? (lapTime / 60) / (lapDistance / 1000) : 0
        let lapType: LapType = currentPhase == .sprint ? .sprint : .recovery

        return Lap(
            number: laps.count + 1,
            distance: lapDistance,
            duration: lapTime,
            averagePace: lapPace,
            averageHeartRate: Int(heartRate),
            timestamp: Date(),
            lapType: lapType
        )
    }

    // MARK: - Record Lap (확인 후 실제 기록) - 기록된 랩 반환
    @discardableResult
    override func recordLap() -> Lap? {
        let lapDistance = distance - (laps.last.map { distance - $0.distance } ?? distance)
        let lapTime = currentLapTime
        let lapPace = lapTime > 0 && lapDistance > 0 ? (lapTime / 60) / (lapDistance / 1000) : 0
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
        lastLapEndDistance = distance  // 현재 거리 저장
        togglePhase()
        return lap
    }

    // MARK: - Pace Alert Check
    // 현재 페이스를 목표와 비교하여 알람 여부 결정
    func checkPaceAlert() {
        guard isRunning, currentPace > 0, currentPace.isFinite else {
            isPaceAlert = false
            return
        }

        // 현재 페이스를 초/km로 변환
        let currentPaceSeconds = Int(currentPace * 60)
        // 현재 페이즈의 목표 페이스 (초/km)
        let targetPaceSeconds = currentPhase == .sprint
            ? config.sprintPaceSeconds
            : config.recoveryPaceSeconds
        let threshold = config.paceAlertThreshold

        let diff = currentPaceSeconds - targetPaceSeconds

        if abs(diff) > threshold {
            // 쿨다운 체크
            let now = Date()
            if now.timeIntervalSince(lastAlertTime) >= alertCooldown {
                isPaceAlert = true
                if diff > 0 {
                    // 페이스 숫자가 크다 = 느리다
                    paceAlertMessage = "느림"
                } else {
                    // 페이스 숫자가 작다 = 빠르다
                    paceAlertMessage = "빠름"
                }
                lastAlertTime = now
                HapticHelper.failure()
            }
        } else {
            isPaceAlert = false
            paceAlertMessage = ""
        }
    }

    // MARK: - Toggle Phase (질주 ↔ 회복)
    private func togglePhase() {
        if currentPhase == .sprint {
            currentPhase = .recovery
            targetPace = config.recoveryPace
        } else {
            currentPhase = .sprint
            targetPace = config.sprintPace
            currentSet += 1
        }

        currentPhaseDistance = 0.0
        isPaceAlert = false
        paceAlertMessage = ""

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
