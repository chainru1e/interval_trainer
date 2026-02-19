//
//  WorkoutManager.swift
//  HIIT Watch App
//
//  Created by 조승범 on 12/24/25.
//


import Foundation
import HealthKit
import CoreLocation
import Combine

class WorkoutManager: NSObject, ObservableObject {
    
    // MARK: - Published Properties (UI 바인딩)
    @Published var isRunning = false
    @Published var distance: Double = 0              // 미터
    @Published var duration: TimeInterval = 0        // 초
    @Published var currentPace: Double = 0           // 분/km
    @Published var averagePace: Double = 0           // 분/km
    @Published var heartRate: Double = 0             // bpm
    @Published var calories: Double = 0              // kcal
    @Published var cadence: Int = 0                  // spm (steps per minute)
    @Published var laps: [Lap] = []
    @Published var currentLapTime: TimeInterval = 0  // 현재 랩 시간
    
    // MARK: - HealthKit Properties
    private let healthStore = HKHealthStore()
    private var workoutSession: HKWorkoutSession?
    private var workoutBuilder: HKLiveWorkoutBuilder?
    
    // MARK: - Location Properties
    private let locationManager = CLLocationManager()
    private var lastLocation: CLLocation?
    private var locations: [CLLocation] = []
    
    // MARK: - Timer
    private var timer: Timer?
    private var startDate: Date?
    private var pausedDuration: TimeInterval = 0
    private var lastPauseDate: Date?
    
    // MARK: - Lap Tracking
    private var lastLapDistance: Double = 0
    private var lastLapTime: TimeInterval = 0
    private var lastLapDate: Date?
    private var lapStartLocations: [CLLocation] = []
    private var nextAutoLapDistance: Double = 0  // 다음 자동 랩 트리거 거리

    // MARK: - Auto Lap
    @Published var lastAutoLap: Lap?  // 최근 자동 기록된 랩 (UI 표시용)
    @Published var showAutoLapBanner: Bool = false
    private var autoLapBannerTimer: Timer?
    
    // MARK: - Workout Type
    private var currentWorkoutType: WorkoutType = .intervalTrack
    
    // MARK: - Pace Calculation
    private var recentLocations: [CLLocation] = []
    private let maxRecentLocations = 10
    
    // MARK: - Initialization
    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.desiredAccuracy = kCLLocationAccuracyBest
        locationManager.activityType = .fitness
        locationManager.distanceFilter = 5  // 5미터마다 업데이트
        requestAuthorizations()
    }
    
    // MARK: - Authorization
    private func requestAuthorizations() {
        // Location
        locationManager.requestWhenInUseAuthorization()
        
        // HealthKit
        let typesToShare: Set = [
            HKQuantityType.workoutType()
        ]
        
        let typesToRead: Set = [
            HKQuantityType.quantityType(forIdentifier: .heartRate)!,
            HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned)!,
            HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning)!,
            HKQuantityType.quantityType(forIdentifier: .runningStrideLength)!,
            HKQuantityType.quantityType(forIdentifier: .stepCount)!
        ]
        
        healthStore.requestAuthorization(toShare: typesToShare, read: typesToRead) { success, error in
            if let error = error {
                print("HealthKit authorization error: \(error.localizedDescription)")
            }
        }
    }
    
    // MARK: - Workout Control
    func startWorkout(type: WorkoutType) {
        currentWorkoutType = type
        
        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .running
        configuration.locationType = .outdoor
        
        do {
            workoutSession = try HKWorkoutSession(
                healthStore: healthStore,
                configuration: configuration
            )
            workoutBuilder = workoutSession?.associatedWorkoutBuilder()
            
            workoutBuilder?.dataSource = HKLiveWorkoutDataSource(
                healthStore: healthStore,
                workoutConfiguration: configuration
            )
            
            workoutSession?.delegate = self
            workoutBuilder?.delegate = self
            
            // 세션 시작
            let startDate = Date()
            self.startDate = startDate
            self.lastLapDate = startDate

            // 자동 랩 초기화
            let settings = AppSettings.shared
            if settings.autoLapEnabled {
                self.nextAutoLapDistance = Double(settings.autoLapDistance)
            }

            workoutSession?.startActivity(with: startDate)
            workoutBuilder?.beginCollection(withStart: startDate) { [weak self] success, error in
                if success {
                    DispatchQueue.main.async {
                        self?.isRunning = true
                        self?.startTimer()
                        self?.locationManager.startUpdatingLocation()
                    }
                }
            }
        } catch {
            print("Failed to start workout: \(error.localizedDescription)")
        }
    }
    
    func pauseWorkout() {
        workoutSession?.pause()
        isRunning = false
        timer?.invalidate()
        locationManager.stopUpdatingLocation()
        lastPauseDate = Date()
    }
    
    func resumeWorkout() {
        workoutSession?.resume()
        isRunning = true
        
        // 일시정지된 시간 계산
        if let pauseDate = lastPauseDate {
            pausedDuration += Date().timeIntervalSince(pauseDate)
        }
        
        startTimer()
        locationManager.startUpdatingLocation()
    }
    
    func endWorkout() {
        workoutSession?.end()
        isRunning = false
        timer?.invalidate()
        locationManager.stopUpdatingLocation()
    }

    // 운동 삭제 (저장하지 않고 종료)
    func discardWorkout() {
        timer?.invalidate()
        locationManager.stopUpdatingLocation()

        // 세션을 저장하지 않고 종료
        workoutBuilder?.discardWorkout()
        workoutSession?.end()

        isRunning = false
        reset()
    }
    
    // MARK: - Lap Recording - 기록된 랩 반환
    @discardableResult
    func recordLap() -> Lap? {
        guard currentWorkoutType.supportsLaps else { return nil }

        let now = Date()
        let lapDistance = distance - lastLapDistance
        let lapTime = duration - lastLapTime

        // 평균 페이스 계산
        let lapPace = lapTime > 0 && lapDistance > 0 ? (lapTime / 60) / (lapDistance / 1000) : 0

        // 평균 심박수 (현재 심박수로 근사)
        let lapHeartRate = Int(heartRate)

        let lap = Lap(
            number: laps.count + 1,
            distance: lapDistance,
            duration: lapTime,
            averagePace: lapPace,
            averageHeartRate: lapHeartRate,
            timestamp: now,
            lapType: .normal
        )

        laps.append(lap)

        // 다음 랩을 위한 리셋
        lastLapDistance = distance
        lastLapTime = duration
        lastLapDate = now
        currentLapTime = 0

        return lap
    }
    
    // MARK: - Timer
    private func startTimer() {
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            DispatchQueue.main.async {
                guard let self = self, let start = self.startDate else { return }

                // 총 경과 시간 - 일시정지 시간
                let totalElapsed = Date().timeIntervalSince(start)
                self.duration = totalElapsed - self.pausedDuration

                // 현재 랩 시간
                if let lapStart = self.lastLapDate {
                    self.currentLapTime = Date().timeIntervalSince(lapStart)
                }

                // 페이스 업데이트
                self.updatePace()

                // objectWillChange 수동 트리거 (상속 시 필요)
                self.objectWillChange.send()
            }
        }
    }
    
    // MARK: - Pace Calculation
    private func updatePace() {
        // 평균 페이스
        if distance > 0 {
            averagePace = (duration / 60) / (distance / 1000)
        }
        
        // 현재 페이스 (최근 10개 위치 기반)
        if recentLocations.count >= 2 {
            let first = recentLocations.first!
            let last = recentLocations.last!
            
            let recentDistance = last.distance(from: first)
            let recentTime = last.timestamp.timeIntervalSince(first.timestamp)
            
            if recentTime > 0 && recentDistance > 0 {
                let speed = recentDistance / recentTime  // m/s
                // 페이스 = (1000m / 속도) / 60초 = 분/km
                currentPace = speed > 0 ? (1000 / 60) / speed : 0
            }
        }
    }
    
    // MARK: - Get Workout Data
    func getWorkoutData() -> WorkoutData {
        return WorkoutData(
            type: currentWorkoutType,
            startDate: startDate ?? Date(),
            endDate: Date(),
            totalDistance: distance,
            totalDuration: duration,
            averagePace: averagePace,
            averageHeartRate: Int(heartRate),
            totalCalories: calories,
            laps: laps,
            intervalConfig: nil
        )
    }
    
    // MARK: - Auto Lap Check
    private func checkAutoLap() {
        let settings = AppSettings.shared
        guard settings.autoLapEnabled else { return }
        guard nextAutoLapDistance > 0 else { return }

        if distance >= nextAutoLapDistance {
            // 자동 랩 기록
            if let lap = recordLap() {
                lastAutoLap = lap
                showAutoLapBanner = true
                HapticHelper.success()

                // 3초 후 배너 숨김
                autoLapBannerTimer?.invalidate()
                autoLapBannerTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
                    DispatchQueue.main.async {
                        self?.showAutoLapBanner = false
                    }
                }
            }

            // 다음 자동 랩 거리 설정
            nextAutoLapDistance += Double(settings.autoLapDistance)
        }
    }

    // MARK: - Reset
    func reset() {
        distance = 0
        duration = 0
        currentPace = 0
        averagePace = 0
        heartRate = 0
        calories = 0
        cadence = 0
        laps = []
        currentLapTime = 0
        
        lastLocation = nil
        locations = []
        recentLocations = []
        
        startDate = nil
        pausedDuration = 0
        lastPauseDate = nil
        
        lastLapDistance = 0
        lastLapTime = 0
        lastLapDate = nil
        nextAutoLapDistance = 0
        lastAutoLap = nil
        showAutoLapBanner = false
        autoLapBannerTimer?.invalidate()
    }
}

// MARK: - HKWorkoutSessionDelegate
extension WorkoutManager: HKWorkoutSessionDelegate {
    func workoutSession(_ workoutSession: HKWorkoutSession,
                       didChangeTo toState: HKWorkoutSessionState,
                       from fromState: HKWorkoutSessionState,
                       date: Date) {
        DispatchQueue.main.async {
            switch toState {
            case .running:
                self.isRunning = true
            case .paused:
                self.isRunning = false
            case .ended:
                self.isRunning = false
                self.saveWorkout()
            default:
                break
            }
        }
    }
    
    func workoutSession(_ workoutSession: HKWorkoutSession,
                       didFailWithError error: Error) {
        print("Workout session failed: \(error.localizedDescription)")
    }
    
    private func saveWorkout() {
        guard let builder = workoutBuilder else { return }
        
        builder.endCollection(withEnd: Date()) { success, error in
            builder.finishWorkout { workout, error in
                if let workout = workout {
                    print("Workout saved: \(workout)")
                }
            }
        }
    }
}

// MARK: - HKLiveWorkoutBuilderDelegate
extension WorkoutManager: HKLiveWorkoutBuilderDelegate {
    func workoutBuilder(_ workoutBuilder: HKLiveWorkoutBuilder,
                       didCollectDataOf collectedTypes: Set<HKSampleType>) {
        for type in collectedTypes {
            guard let quantityType = type as? HKQuantityType else { continue }
            
            let statistics = workoutBuilder.statistics(for: quantityType)
            
            DispatchQueue.main.async {
                switch quantityType {
                case HKQuantityType.quantityType(forIdentifier: .heartRate):
                    let heartRateUnit = HKUnit.count().unitDivided(by: .minute())
                    self.heartRate = statistics?.mostRecentQuantity()?.doubleValue(for: heartRateUnit) ?? 0

                case HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned):
                    let energyUnit = HKUnit.kilocalorie()
                    self.calories = statistics?.sumQuantity()?.doubleValue(for: energyUnit) ?? 0

                case HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning):
                    let distanceUnit = HKUnit.meter()
                    let newDistance = statistics?.sumQuantity()?.doubleValue(for: distanceUnit) ?? 0
                    if newDistance > self.distance {
                        self.distance = newDistance
                        // 자동 랩 체크
                        self.checkAutoLap()
                    }

                case HKQuantityType.quantityType(forIdentifier: .stepCount):
                    // 케이던스 계산 (분당 걸음 수)
                    if self.duration > 0 {
                        let totalSteps = statistics?.sumQuantity()?.doubleValue(for: .count()) ?? 0
                        let minutes = self.duration / 60.0
                        if minutes > 0 {
                            self.cadence = Int(totalSteps / minutes)
                        }
                    }

                default:
                    break
                }
            }
        }
    }
    
    func workoutBuilderDidCollectEvent(_ workoutBuilder: HKLiveWorkoutBuilder) {
        // 워크아웃 이벤트 처리 (필요시)
    }
}

// MARK: - CLLocationManagerDelegate
extension WorkoutManager: CLLocationManagerDelegate {
    func locationManager(_ manager: CLLocationManager,
                        didUpdateLocations locations: [CLLocation]) {
        guard let location = locations.last else { return }
        
        // 정확도 필터링 (50m 이상 오차는 무시)
        guard location.horizontalAccuracy < 50 else { return }
        
        // 위치 저장
        self.locations.append(location)
        
        // 최근 위치 업데이트 (페이스 계산용)
        recentLocations.append(location)
        if recentLocations.count > maxRecentLocations {
            recentLocations.removeFirst()
        }
        
        // 거리는 HealthKit에서 수집 (HKLiveWorkoutBuilderDelegate)
        lastLocation = location
    }
    
    func locationManager(_ manager: CLLocationManager,
                        didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }
}
