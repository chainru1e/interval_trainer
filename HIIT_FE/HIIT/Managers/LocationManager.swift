import Foundation
import CoreLocation
import Combine

/// GPS 기반 실시간 러닝 트래커
/// - 거리/시간 기반 페이스 계산 (CLLocation.speed보다 정확)
/// - 정확도 기반 가중치 적용 (점진적 신뢰도)
/// - GPS 드리프트 방지 + 도심 환경 대응
@MainActor
final class LocationManager: NSObject, ObservableObject {

    // MARK: - Published Properties

    @Published var totalDistance: Double = 0          // 미터
    @Published var currentPace: Double = 0            // 분/km (예: 5.5 = 5'30")
    @Published var averagePace: Double = 0            // 분/km
    @Published var currentSpeed: Double = 0           // m/s
    @Published var totalCalories: Double = 0          // kcal
    @Published var elapsedTime: TimeInterval = 0      // 초
    @Published var isTracking = false
    @Published var gpsSignalStrength: GPSSignal = .searching  // GPS 상태 표시용

    // Interval용: 현재 랩 거리
    @Published var currentLapDistance: Double = 0     // 미터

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

    // MARK: - Internal State

    private var locationManager: CLLocationManager?
    private var lastValidLocation: CLLocation?
    private var startDate: Date?
    private var timer: Timer?
    private var isPaused = false
    private var pausedDuration: TimeInterval = 0
    private var pauseStartDate: Date?

    // 페이스 계산: 거리/시간 기반 (최근 구간)
    private var segmentLocations: [CLLocation] = []
    private let segmentWindowSize = 10                 // 최근 10개 위치로 순간 속도 계산

    // 이동평균 smoothing
    private var recentPaces: [Double] = []
    private let paceSmoothing = 8                      // 최근 8개 페이스로 smoothing

    // GPS 안정화
    private var gpsWarmupComplete = false
    private var locationCount = 0
    private let warmupCount = 3

    // 정지 감지
    private var stationaryCount = 0
    private let stationaryThreshold = 5                // 5회 연속 미이동 시 정지 판정

    // 칼로리 계산용
    var userWeightKg: Double {
        let saved = UserDefaults.standard.double(forKey: "userWeightKg")
        return saved > 0 ? saved : 70.0
    }

    // MARK: - Lifecycle

    override init() {
        super.init()
    }

    func startTracking() {
        guard !isTracking else { return }

        // 상태 초기화
        totalDistance = 0
        currentLapDistance = 0
        currentPace = 0
        averagePace = 0
        currentSpeed = 0
        totalCalories = 0
        elapsedTime = 0
        lastValidLocation = nil
        segmentLocations = []
        recentPaces = []
        gpsWarmupComplete = false
        locationCount = 0
        pausedDuration = 0
        stationaryCount = 0
        gpsSignalStrength = .searching

        locationManager = CLLocationManager()
        locationManager?.delegate = self
        locationManager?.desiredAccuracy = kCLLocationAccuracyBest
        locationManager?.distanceFilter = 3             // 3m — 촘촘한 업데이트 (필터링은 소프트웨어에서)
        locationManager?.activityType = .fitness
        locationManager?.allowsBackgroundLocationUpdates = false
        locationManager?.requestWhenInUseAuthorization()
        locationManager?.startUpdatingLocation()

        startDate = Date()
        isTracking = true
        isPaused = false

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

    func stopTracking() {
        isTracking = false
        timer?.invalidate()
        timer = nil
        locationManager?.stopUpdatingLocation()
        locationManager = nil
    }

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

    // MARK: - Pace Calculation (거리/시간 기반)

    private func calculateSegmentSpeed() -> Double? {
        guard segmentLocations.count >= 3 else { return nil }  // 최소 3개 필요

        // 가장 오래된 것과 최신 것 사이의 거리/시간
        let first = segmentLocations.first!
        let last = segmentLocations.last!

        let distance = last.distance(from: first)
        let time = last.timestamp.timeIntervalSince(first.timestamp)

        guard time > 1.0 else { return nil }  // 최소 1초 간격

        let speed = distance / time

        // CLLocation.speed로 보정 (있으면)
        if last.speed > 0 {
            // 세그먼트 속도와 CLLocation 속도의 가중 평균
            // 세그먼트 70%, CLLocation 30%
            return speed * 0.7 + last.speed * 0.3
        }

        return speed
    }

    private func updateCurrentPace() {
        if let segmentSpeed = calculateSegmentSpeed(), segmentSpeed > 0.3 {
            let paceMinPerKm = (1000.0 / segmentSpeed) / 60.0

            // 비현실적 페이스 필터 (1분/km ~ 30분/km)
            // 30분/km까지 허용하여 느린 걷기/조깅도 커버
            guard paceMinPerKm > 1.0 && paceMinPerKm < 30.0 else { return }

            stationaryCount = 0

            // 이동평균 smoothing
            recentPaces.append(paceMinPerKm)
            if recentPaces.count > paceSmoothing {
                recentPaces.removeFirst()
            }

            // Trimmed mean (극단값 제거)
            let sorted = recentPaces.sorted()
            if sorted.count >= 4 {
                let trimmed = Array(sorted.dropFirst().dropLast())
                currentPace = trimmed.reduce(0, +) / Double(trimmed.count)
            } else {
                currentPace = recentPaces.reduce(0, +) / Double(recentPaces.count)
            }

            currentSpeed = segmentSpeed
        } else {
            // 이동 없음 감지
            stationaryCount += 1
            if stationaryCount >= stationaryThreshold {
                currentSpeed = 0
                // 페이스는 마지막 값 유지 (0으로 리셋하지 않음)
            }
        }
    }

    private func updateAveragePace() {
        if totalDistance > 30 && elapsedTime > 5 {
            averagePace = (elapsedTime / 60.0) / (totalDistance / 1000.0)
        }
    }

    // MARK: - GPS Signal Strength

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
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard !isPaused else { return }

            for location in locations {
                // ========================================
                // 정확도 필터: 50m까지 허용 (도심 대응)
                // 단, 정확도에 따라 가중치를 달리 적용
                // ========================================
                guard location.horizontalAccuracy >= 0,
                      location.horizontalAccuracy < 50 else { continue }

                // 너무 오래된 위치 무시
                guard abs(location.timestamp.timeIntervalSinceNow) < 10 else { continue }

                // GPS 신호 상태 업데이트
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

                if let last = lastValidLocation {
                    let delta = location.distance(from: last)
                    let timeDelta = location.timestamp.timeIntervalSince(last.timestamp)

                    guard timeDelta > 0 else { continue }

                    // 순간 속도 필터: 50km/h 이상이면 GPS 튐
                    let instantSpeed = delta / timeDelta
                    guard instantSpeed < 13.9 else { continue }

                    // ========================================
                    // 정확도 기반 최소 이동 필터
                    // 정확도가 좋으면 → 작은 이동도 인정
                    // 정확도가 나쁘면 → 큰 이동만 인정
                    // ========================================
                    let combinedAccuracy = (location.horizontalAccuracy + last.horizontalAccuracy) / 2.0
                    let minMove: Double
                    if combinedAccuracy < 10 {
                        minMove = 1.0          // 정확도 좋음: 1m 이상이면 이동
                    } else if combinedAccuracy < 25 {
                        minMove = 3.0          // 보통: 3m 이상
                    } else {
                        minMove = combinedAccuracy * 0.3  // 나쁨: 정확도의 30% 이상
                    }

                    if delta >= minMove {
                        // 정확도에 따른 가중치 (정확할수록 1.0, 부정확하면 할인)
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

                // 세그먼트 버퍼
                segmentLocations.append(location)
                if segmentLocations.count > segmentWindowSize {
                    segmentLocations.removeFirst()
                }

                // 순간 페이스 업데이트
                updateCurrentPace()
            }
        }
    }

    nonisolated func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        print("📍 Location error: \(error.localizedDescription)")
    }

    nonisolated func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        Task { @MainActor in
            switch manager.authorizationStatus {
            case .authorizedWhenInUse, .authorizedAlways:
                if isTracking {
                    manager.startUpdatingLocation()
                }
            case .denied, .restricted:
                print("📍 Location permission denied")
            default:
                break
            }
        }
    }
}
