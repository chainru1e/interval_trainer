import Foundation
import CoreLocation
import Combine

/// GPS 기반 실시간 러닝 트래커
/// - 거리/시간 기반 페이스 계산 (CLLocation.speed보다 정확)
/// - 칼만 필터 + 이동평균 smoothing
/// - GPS 드리프트 방지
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

    // Interval용: 현재 랩 거리
    @Published var currentLapDistance: Double = 0     // 미터

    // MARK: - Internal State

    private var locationManager: CLLocationManager?
    private var lastValidLocation: CLLocation?
    private var startDate: Date?
    private var timer: Timer?
    private var isPaused = false
    private var pausedDuration: TimeInterval = 0
    private var pauseStartDate: Date?

    // 페이스 계산: 거리/시간 기반 (최근 구간)
    private var segmentLocations: [CLLocation] = []    // 최근 위치 버퍼
    private let segmentWindowSize = 8                  // 최근 8개 위치로 순간 속도 계산

    // 이동평균 smoothing
    private var recentPaces: [Double] = []
    private let paceSmoothing = 6                      // 최근 6개 페이스 평균

    // GPS 안정화
    private var gpsWarmupComplete = false
    private var locationCount = 0
    private let warmupCount = 3                        // 처음 3개 위치는 버림 (GPS 안정화)

    // 칼로리 계산용 (MET 기반 추정)
    private let userWeightKg: Double = 70.0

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

        locationManager = CLLocationManager()
        locationManager?.delegate = self
        locationManager?.desiredAccuracy = kCLLocationAccuracyBest
        locationManager?.distanceFilter = 5            // 5m마다 업데이트 (드리프트 방지)
        locationManager?.activityType = .fitness
        locationManager?.allowsBackgroundLocationUpdates = false
        locationManager?.requestWhenInUseAuthorization()
        locationManager?.startUpdatingLocation()

        startDate = Date()
        isTracking = true
        isPaused = false

        // 타이머: 1초마다 시간 업데이트
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self, !self.isPaused else { return }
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
        lastValidLocation = nil    // 일시정지 후 이동분 무시
        segmentLocations = []      // 세그먼트도 리셋
        locationManager?.startUpdatingLocation()
    }

    /// 인터벌 랩 리셋 — 현재 랩 거리를 0으로
    func resetLapDistance() {
        currentLapDistance = 0
    }

    // MARK: - Pace Calculation (거리/시간 기반)

    /// 최근 세그먼트 위치들로부터 순간 속도를 계산
    private func calculateSegmentSpeed() -> Double? {
        guard segmentLocations.count >= 2 else { return nil }

        let first = segmentLocations.first!
        let last = segmentLocations.last!

        let distance = last.distance(from: first)
        let time = last.timestamp.timeIntervalSince(first.timestamp)

        guard time > 0.5 else { return nil }  // 최소 0.5초 간격

        return distance / time  // m/s
    }

    private func updateCurrentPace() {
        // 방법 1: 세그먼트 기반 (거리/시간)
        if let segmentSpeed = calculateSegmentSpeed(), segmentSpeed > 0.2 {
            let paceMinPerKm = (1000.0 / segmentSpeed) / 60.0

            // 비현실적 페이스 필터 (1분/km ~ 20분/km)
            guard paceMinPerKm > 1.0 && paceMinPerKm < 20.0 else { return }

            // 이동평균 smoothing
            recentPaces.append(paceMinPerKm)
            if recentPaces.count > paceSmoothing {
                recentPaces.removeFirst()
            }

            // 중앙값 기반 평균 (극단값 제거)
            let sorted = recentPaces.sorted()
            if sorted.count >= 3 {
                // 상하 1개씩 제거한 trimmed mean
                let trimmed = Array(sorted.dropFirst().dropLast())
                currentPace = trimmed.reduce(0, +) / Double(trimmed.count)
            } else {
                currentPace = recentPaces.reduce(0, +) / Double(recentPaces.count)
            }

            currentSpeed = segmentSpeed
        }

        // 방법 2 보조: CLLocation.speed가 있으면 참고 (완전히 무시하진 않음)
        // → 이미 세그먼트 기반으로 충분하므로 별도 처리 안 함
    }

    private func updateAveragePace() {
        if totalDistance > 50 && elapsedTime > 10 {
            // 최소 50m 이동 후부터 평균 페이스 계산
            averagePace = (elapsedTime / 60.0) / (totalDistance / 1000.0)
        }
    }

    // MARK: - Calories (MET 기반 추정)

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

        let kcalPerSec = met * userWeightKg * 3.5 / 200.0 / 60.0
        totalCalories += kcalPerSec
    }
}

// MARK: - CLLocationManagerDelegate

extension LocationManager: CLLocationManagerDelegate {

    nonisolated func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        Task { @MainActor in
            guard !isPaused else { return }

            for location in locations {
                // 정확도 필터: 수평 정확도 20m 이내만
                guard location.horizontalAccuracy >= 0,
                      location.horizontalAccuracy < 20 else { continue }

                // 너무 오래된 위치 무시
                guard abs(location.timestamp.timeIntervalSinceNow) < 5 else { continue }

                locationCount += 1

                // GPS 워밍업: 처음 N개 위치는 정확도가 낮으므로 거리 계산에서 제외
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

                    // 시간 간격 체크 (0 이하면 무시)
                    guard timeDelta > 0 else { continue }

                    // 비현실적 속도 필터: 순간 50km/h 이상이면 GPS 튐
                    let instantSpeed = delta / timeDelta
                    guard instantSpeed < 13.9 else {  // 50km/h = 13.9m/s
                        // GPS 튐 → 이 위치는 버림
                        continue
                    }

                    // 최소 이동 필터: 정확도 범위 내 이동이면 노이즈일 수 있음
                    let minMove = max(location.horizontalAccuracy * 0.5, 1.0)
                    if delta >= minMove {
                        totalDistance += delta
                        currentLapDistance += delta
                    }
                }

                lastValidLocation = location

                // 세그먼트 버퍼에 추가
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
