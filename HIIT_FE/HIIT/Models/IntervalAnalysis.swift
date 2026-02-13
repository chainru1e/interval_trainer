import Foundation

/// 인터벌 분석 데이터 모델
/// 실제 계산 로직은 추후 백엔드/AI에서 제공 예정
struct IntervalAnalysis {
    var vo2max: Double?             // 예상 VO2max (ml/kg/min)
    var lactateThreshold: Double?   // 젖산역치 페이스 (min/km)
    var runningEconomy: Double?     // 러닝 이코노미 (ml/kg/km)
    var trainingEffect: Double?     // 트레이닝 효과 (1.0 ~ 5.0)
    var lastUpdated: Date?

    static let empty = IntervalAnalysis()

    // VO2max 등급
    var vo2maxGrade: String? {
        guard let vo2 = vo2max else { return nil }
        switch vo2 {
        case 55...: return "우수"
        case 45..<55: return "양호"
        case 35..<45: return "보통"
        default: return "향상 필요"
        }
    }

    // 트레이닝 효과 등급
    var trainingEffectGrade: String? {
        guard let te = trainingEffect else { return nil }
        switch te {
        case 4.0...: return "최대"
        case 3.0..<4.0: return "높음"
        case 2.0..<3.0: return "유지"
        case 1.0..<2.0: return "가벼움"
        default: return "-"
        }
    }

    // 젖산역치 포맷팅
    var formattedLactateThreshold: String? {
        guard let lt = lactateThreshold, lt > 0 else { return nil }
        let min = Int(lt)
        let sec = Int((lt - Double(min)) * 60)
        return String(format: "%d'%02d\"/km", min, sec)
    }

    // DTO → 모델 변환
    static func from(_ dto: AnalysisResponseDTO) -> IntervalAnalysis {
        var analysis = IntervalAnalysis()
        analysis.vo2max = dto.vo2max
        analysis.lactateThreshold = dto.lactateThreshold
        analysis.runningEconomy = dto.runningEconomy
        analysis.trainingEffect = dto.trainingEffect
        if let dateStr = dto.lastUpdated {
            let formatter = ISO8601DateFormatter()
            analysis.lastUpdated = formatter.date(from: dateStr)
        }
        return analysis
    }
}
