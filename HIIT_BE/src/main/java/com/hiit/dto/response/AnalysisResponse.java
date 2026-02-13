package com.hiit.dto.response;

import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AnalysisResponse {

    private Double vo2max;            // 예상 VO2max (ml/kg/min)
    private Double lactateThreshold;  // 젖산역치 페이스 (min/km)
    private Double runningEconomy;    // 러닝 이코노미 (ml/kg/km)
    private Double trainingEffect;    // 트레이닝 효과 (1.0 ~ 5.0)
    private String lastUpdated;       // 마지막 분석 시간 (ISO 8601)
}
