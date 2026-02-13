import Foundation

// MARK: - 인터벌 분석 응답
struct AnalysisResponseDTO: Decodable {
    let vo2max: Double?
    let lactateThreshold: Double?   // 젖산역치 페이스 (min/km)
    let runningEconomy: Double?     // 러닝 이코노미 (ml/kg/km)
    let trainingEffect: Double?     // 트레이닝 효과 (1.0 ~ 5.0)
    let lastUpdated: String?        // ISO 8601
}
