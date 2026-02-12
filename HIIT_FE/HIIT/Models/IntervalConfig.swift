import Foundation

/// 인터벌 러닝 설정 모델
/// - Watch 앱과 동일한 설정 항목
/// - UserDefaults로 마지막 설정 자동 저장/복원
struct IntervalConfig: Codable, Equatable {
    var totalSets: Int = 7
    var sprintDistance: Int = 400          // meters
    var sprintPaceSeconds: Int = 270       // 4'30" per km
    var recoveryPaceSeconds: Int = 360     // 6'00" per km
    var paceAlertThreshold: Int = 5        // ±5초
    var lane: Int = 1                      // 트랙 레인 1~8

    // MARK: - Computed Properties

    /// 트랙 레인별 실제 1랩 거리 (400m + 레인 오프셋)
    var lapDistance: Int {
        400 + (lane - 1) * 8
    }

    /// 질주 페이스 (분/km 소수) — 예: 4.5 = 4'30"
    var sprintPace: Double {
        Double(sprintPaceSeconds) / 60.0
    }

    /// 회복 페이스 (분/km 소수)
    var recoveryPace: Double {
        Double(recoveryPaceSeconds) / 60.0
    }

    /// 예상 총 거리 (질주 + 회복)
    var estimatedTotalDistance: Int {
        sprintDistance * totalSets * 2
    }

    /// 질주 페이스 문자열 — "4'30\""
    var sprintPaceString: String {
        Self.paceString(from: sprintPaceSeconds)
    }

    /// 회복 페이스 문자열 — "6'00\""
    var recoveryPaceString: String {
        Self.paceString(from: recoveryPaceSeconds)
    }

    // MARK: - Helpers

    static func paceString(from totalSeconds: Int) -> String {
        let minutes = totalSeconds / 60
        let seconds = totalSeconds % 60
        return String(format: "%d'%02d\"", minutes, seconds)
    }

    static let distanceOptions: [Int] = [200, 300, 400, 600, 800, 1000]

    // MARK: - UserDefaults Persistence

    private static let storageKey = "IntervalConfig.last"

    func save() {
        if let data = try? JSONEncoder().encode(self) {
            UserDefaults.standard.set(data, forKey: Self.storageKey)
        }
    }

    static func loadLast() -> IntervalConfig {
        guard let data = UserDefaults.standard.data(forKey: storageKey),
              let config = try? JSONDecoder().decode(IntervalConfig.self, from: data) else {
            return IntervalConfig()
        }
        return config
    }
}
