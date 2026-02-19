//
//  iPhoneWorkoutManager.swift
//  HIIT
//
//  GPS 기반 iPhone 운동 매니저 + HealthKit 연동
//  - 거리/페이스: GPS 기반 (기존 LocationManager 알고리즘)
//  - 칼로리: MET 기반 계산 (추후 정교화 가능)
//  - 심박수: HealthKit 앵커 쿼리 (Watch 페어링 시)
//  - 백그라운드: allowsBackgroundLocationUpdates = true
//  - 운동 완료 시 HKWorkoutBuilder로 HealthKit에 기록 저장
//

import Foundation
import HealthKit
import CoreLocation
import Combine

// MARK: - GPS Signal

enum GPSSignal: String {
    case strong = "강함"
    case good = "양호"
    case weak = "약함"
    case searching = "검색 중"

    var icon: String {
        switch self {
        case .strong: return "location.fill"
        case .good: return "location.fill"
        case .weak: return "location.slash"
        case .searching: return "location.magnifyingglass"
        }
    }
}

// MARK: - iPhoneWorkoutManager

@MainActor
final class iPhoneWorkoutManager: NSObject, ObservableObject {

    // MARK: - Published Properties (기존 LocationManager와 동일 인터페이스)

    @Published var totalDistance: Double = 0          // 미터 (GPS)
    @Published var currentPace: Double = 0            // 분/km (GPS 실시간)
    @Published var averagePace: Double = 0            // 분/km
    @Published var currentSpeed: Double = 0           // m/s (GPS)
    @Published var totalCalories: Double = 0          // kcal (MET 기반)
    @Published var elapsedTime: TimeInterval = 0      // 초
    @Published var heartRate: Double = 0              // bpm (HealthKit)
    @Published var isTracking = false
    @Published var gpsSignalStrength: GPSSignal = .searching

    // Interval용: 현재 랩 거리
    @Published var currentLapDistance: Double = 0     // 미터

    // MARK: - HealthKit

    private let healthStore = HKHealthStore()
    private var heartRateQuery: HKAnchoredObjectQuery?
    private var workoutStartDate: Date?

    // MARK: - Location

    private var locationManager: CLLocationManager?
    private var lastValidLocation: CLLocation?
    private var segmentLocations: [CLLocation] = []
    private let segmentWindowSize = 10

    // 페이스 이동평균 smoothing
    private var recentPaces: [Double] = []
    private let paceSmoothing = 8

    // GPS 안정화
    private var gpsWarmupComplete = false
    private var locationCount = 0
    private let warmupCount = 3

    // 정지 감지
    private var stationaryCount = 0
    private let stationaryThreshold = 5

    // MARK: - Timer & State

    private var timer: Timer?
    private var startDate: Date?
    private var isPaused = false
    private var pausedDuration: TimeInterval = 0
    private var pauseStartDate: Date?

    // 칼로리 계산용
    private var userWeightKg: Double {
        let saved = UserDefaults.standard.double(forKey: "userWeightKg")
        return saved > 0 ? saved : 70.0
    }

    // MARK: - Lifecycle

    override init() {
        super.init()
    }

    // MARK: - Start

    func startTracking() {
        guard !isTracking else { return }
        resetState()

        // GPS 설정 (백그라운드 활성화)
        locationManager = CLLocationManager()
        locationManager?.delegate = self
        locationManager?.desiredAccuracy = kCLLocationAccuracyBest
        locationManager?.distanceFilter = 3
        locationManager?.activityType = .fitness
        locationManager?.allowsBackgroundLocationUpdates = true
        locationManager?.showsBackgroundLocationIndicator = true
        locationManager?.requestWhenInUseAuthorization()
        locationManager?.startUpdatingLocation()

        let now = Date()
        startDate = now
        workoutStartDate = now
        isTracking = true
        isPaused = false

        // 심박수 실시간 모니터링 시작 (Watch 페어링 시)
        startHeartRateQuery()

        // 타이머
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self else { return }
            Task { @MainActor [weak self] in
                guard let self, !self.isPaused else { return }
                self.elapsedTime += 1
                self.updateCalories()
                self.updateAveragePace()
            }
        }
    }

    // MARK: - Stop

    func stopTracking() {
        isTracking = false
        timer?.invalidate()
        timer = nil
        locationManager?.stopUpdatingLocation()
        locationManager = nil

        // 심박수 쿼리 중지
        stopHeartRateQuery()

        // HealthKit에 운동 기록 저장
        saveWorkoutToHealthKit()
    }

    // MARK: - Pause / Resume

    func pause() {
        isPaused = true
        pauseStartDate = Date()
        locationManager?.stopUpdatingLocation()
    }

    func resume() {
        isPaused = false
        if let pauseStart = pauseStartDate {
            pausedDuration += Date().timeIntervalSince(pauseStart)
        }
        pauseStartDate = nil
        lastValidLocation = nil
        segmentLocations = []
        locationManager?.startUpdatingLocation()
    }

    func resetLapDistance() {
        currentLapDistance = 0
    }

    // MARK: - Heart Rate (HealthKit Anchored Query)

    private func startHeartRateQuery() {
        guard HKHealthStore.isHealthDataAvailable() else { return }
        guard let heartRateType = HKQuantityType.quantityType(forIdentifier: .heartRate) else { return }

        let predicate = HKQuery.predicateForSamples(
            withStart: Date(),
            end: nil,
            options: .strictStartDate
        )

        let query = HKAnchoredObjectQuery(
            type: heartRateType,
            predicate: predicate,
            anchor: nil,
            limit: HKObjectQueryNoLimit
        ) { [weak self] _, samples, _, _, _ in
            self?.processHeartRateSamples(samples)
        }

        query.updateHandler = { [weak self] _, samples, _, _, _ in
            self?.processHeartRateSamples(samples)
        }

        heartRateQuery = query
        healthStore.execute(query)
    }

    private func stopHeartRateQuery() {
        if let query = heartRateQuery {
            healthStore.stop(query)
            heartRateQuery = nil
        }
    }

    private nonisolated func processHeartRateSamples(_ samples: [HKSample]?) {
        guard let quantitySamples = samples as? [HKQuantitySample],
              let latestSample = quantitySamples.last else { return }

        let hr = latestSample.quantity.doubleValue(
            for: HKUnit.count().unitDivided(by: .minute())
        )

        Task { @MainActor [weak self] in
            self?.heartRate = hr
        }
    }

    // MARK: - Save Workout to HealthKit

    private func saveWorkoutToHealthKit() {
        guard let start = workoutStartDate else { return }
        let end = Date()

        // MainActor 프로퍼티 값을 로컬에 캡처
        let distanceValue = totalDistance
        let caloriesValue = totalCalories

        guard distanceValue > 0 || elapsedTime > 0 else { return }

        let configuration = HKWorkoutConfiguration()
        configuration.activityType = .running
        configuration.locationType = .outdoor

        let builder = HKWorkoutBuilder(healthStore: healthStore, configuration: configuration, device: .local())

        builder.beginCollection(withStart: start) { success, error in
            guard success else { return }

            var samples: [HKSample] = []

            // 거리 샘플
            if distanceValue > 0,
               let distanceType = HKQuantityType.quantityType(forIdentifier: .distanceWalkingRunning) {
                let distanceQuantity = HKQuantity(unit: .meter(), doubleValue: distanceValue)
                let distanceSample = HKQuantitySample(
                    type: distanceType,
                    quantity: distanceQuantity,
                    start: start,
                    end: end
                )
                samples.append(distanceSample)
            }

            // 칼로리 샘플
            if caloriesValue > 0,
               let calorieType = HKQuantityType.quantityType(forIdentifier: .activeEnergyBurned) {
                let calorieQuantity = HKQuantity(unit: .kilocalorie(), doubleValue: caloriesValue)
                let calorieSample = HKQuantitySample(
                    type: calorieType,
                    quantity: calorieQuantity,
                    start: start,
                    end: end
                )
                samples.append(calorieSample)
            }

            if !samples.isEmpty {
                builder.add(samples) { success, error in
                    guard success else { return }
                    self.finishBuilderAsync(builder, end: end)
                }
            } else {
                self.finishBuilderAsync(builder, end: end)
            }
        }
    }

    private nonisolated func finishBuilderAsync(_ builder: HKWorkoutBuilder, end: Date) {
        builder.endCollection(withEnd: end) { success, error in
            guard success else { return }
            builder.finishWorkout { workout, error in
                if let workout = workout {
                    print("Workout saved to Health: \(workout)")
                }
            }
        }
    }

    // MARK: - Pace Calculation (GPS 기반, 기존 알고리즘)

    private func calculateSegmentSpeed() -> Double? {
        guard segmentLocations.count >= 3 else { return nil }

        let first = segmentLocations.first!
        let last = segmentLocations.last!

        let distance = last.distance(from: first)
        let time = last.timestamp.timeIntervalSince(first.timestamp)

        guard time > 1.0 else { return nil }

        let speed = distance / time

        if last.speed > 0 {
            return speed * 0.7 + last.speed * 0.3
        }

        return speed
    }

    private func updateCurrentPace() {
        if let segmentSpeed = calculateSegmentSpeed(), segmentSpeed > 0.3 {
            let paceMinPerKm = (1000.0 / segmentSpeed) / 60.0

            guard paceMinPerKm > 1.0 && paceMinPerKm < 30.0 else { return }

            stationaryCount = 0

            recentPaces.append(paceMinPerKm)
            if recentPaces.count > paceSmoothing {
                recentPaces.removeFirst()
            }

            let sorted = recentPaces.sorted()
            if sorted.count >= 4 {
                let trimmed = Array(sorted.dropFirst().dropLast())
                currentPace = trimmed.reduce(0, +) / Double(trimmed.count)
            } else {
                currentPace = recentPaces.reduce(0, +) / Double(recentPaces.count)
            }

            currentSpeed = segmentSpeed
        } else {
            stationaryCount += 1
            if stationaryCount >= stationaryThreshold {
                currentSpeed = 0
            }
        }
    }

    private func updateAveragePace() {
        if totalDistance > 30 && elapsedTime > 5 {
            averagePace = (elapsedTime / 60.0) / (totalDistance / 1000.0)
        }
    }

    // MARK: - GPS Signal

    private func updateGPSSignal(accuracy: Double) {
        if accuracy < 10 {
            gpsSignalStrength = .strong
        } else if accuracy < 25 {
            gpsSignalStrength = .good
        } else if accuracy < 50 {
            gpsSignalStrength = .weak
        } else {
            gpsSignalStrength = .searching
        }
    }

    // MARK: - Calories (MET 기반)

    private func updateCalories() {
        let speedKmH = currentSpeed * 3.6
        let met: Double
        if speedKmH < 4 {
            met = 2.0
        } else if speedKmH < 8 {
            met = 3.5 + (speedKmH - 4) * 1.1
        } else if speedKmH < 12 {
            met = 8.0 + (speedKmH - 8) * 1.0
        } else {
            met = 12.0 + (speedKmH - 12) * 0.8
        }

        let weight = userWeightKg
        let kcalPerSec = met * weight * 3.5 / 200.0 / 60.0
        totalCalories += kcalPerSec
    }

    // MARK: - Reset

    private func resetState() {
        totalDistance = 0
        currentLapDistance = 0
        currentPace = 0
        averagePace = 0
        currentSpeed = 0
        totalCalories = 0
        heartRate = 0
        elapsedTime = 0
        isTracking = false
        gpsSignalStrength = .searching

        lastValidLocation = nil
        segmentLocations = []
        recentPaces = []
        gpsWarmupComplete = false
        locationCount = 0
        stationaryCount = 0
        pausedDuration = 0
        isPaused = false
        workoutStartDate = nil
    }
}

// MARK: - CLLocationManagerDelegate

extension iPhoneWorkoutManager: CLLocationManagerDelegate {
    nonisolated func locationManager(_ manager: CLLocationManager,
                                      didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard !isPaused else { return }

            for location in locations {
                guard location.horizontalAccuracy >= 0,
                      location.horizontalAccuracy < 50,
                      abs(location.timestamp.timeIntervalSinceNow) < 10 else { continue }

                updateGPSSignal(accuracy: location.horizontalAccuracy)

                locationCount += 1

                // GPS 워밍업
                if locationCount <= warmupCount {
                    lastValidLocation = location
                    segmentLocations = [location]
                    if locationCount == warmupCount {
                        gpsWarmupComplete = true
                    }
                    continue
                }

                // 거리 계산
                if let last = lastValidLocation {
                    let delta = location.distance(from: last)
                    let timeDelta = location.timestamp.timeIntervalSince(last.timestamp)

                    guard timeDelta > 0 else { continue }

                    // 순간 속도 필터: 50km/h 이상이면 GPS 튐
                    let instantSpeed = delta / timeDelta
                    guard instantSpeed < 13.9 else { continue }

                    // 정확도 기반 최소 이동 필터
                    let combinedAccuracy = (location.horizontalAccuracy + last.horizontalAccuracy) / 2.0
                    let minMove: Double
                    if combinedAccuracy < 10 {
                        minMove = 1.0
                    } else if combinedAccuracy < 25 {
                        minMove = 3.0
                    } else {
                        minMove = combinedAccuracy * 0.3
                    }

                    if delta >= minMove {
                        let weight: Double
                        if combinedAccuracy < 10 {
                            weight = 1.0
                        } else if combinedAccuracy < 25 {
                            weight = 0.95
                        } else {
                            weight = max(0.7, 1.0 - (combinedAccuracy - 25) / 100.0)
                        }

                        let adjustedDelta = delta * weight
                        totalDistance += adjustedDelta
                        currentLapDistance += adjustedDelta
                    }
                }

                lastValidLocation = location

                // 세그먼트 버퍼 (페이스 계산용)
                segmentLocations.append(location)
                if segmentLocations.count > segmentWindowSize {
                    segmentLocations.removeFirst()
                }

                updateCurrentPace()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager,
                                      didFailWithError error: Error) {
        print("Location error: \(error.localizedDescription)")
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                if isTracking {
                    manager.startUpdatingLocation()
                }
            case .denied, .restricted:
                print("Location permission denied")
            default:
                break
            }
        }
    }
}
