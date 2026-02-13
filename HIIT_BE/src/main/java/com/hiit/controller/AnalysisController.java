package com.hiit.controller;

import com.hiit.dto.response.AnalysisResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/analysis")
@RequiredArgsConstructor
public class AnalysisController {

    /**
     * 인터벌 분석 요약 (Placeholder)
     * GET /api/analysis/summary
     *
     * 현재는 null 값을 반환하며, 추후 AI/백엔드 로직으로 실제 값 계산 예정
     */
    @GetMapping("/summary")
    public ResponseEntity<AnalysisResponse> getAnalysisSummary(Authentication authentication) {
        // Placeholder: 모든 값을 null로 반환
        // TODO: 추후 인터벌 운동 데이터 기반 VO2max, 젖산역치 등 계산 로직 구현
        AnalysisResponse response = AnalysisResponse.builder()
                .vo2max(null)
                .lactateThreshold(null)
                .runningEconomy(null)
                .trainingEffect(null)
                .lastUpdated(null)
                .build();

        return ResponseEntity.ok(response);
    }
}
