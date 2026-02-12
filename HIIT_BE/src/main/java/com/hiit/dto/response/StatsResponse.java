package com.hiit.dto.response;

import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class StatsResponse {

    // 전체 통계
    private Long totalWorkouts;
    private Double totalDistance;       // 미터
    private Long totalDuration;         // 초
    private Double avgPace;             // 분/km

    // 기간별 통계 (선택적)
    private Long periodWorkouts;
    private Double periodDistance;
    private Long periodDuration;

    // 개인 기록 (PB)
    @Getter @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class PersonalRecord {
        private String distance;        // "1km", "5km", "10km", "half", "full"
        private Double bestPace;        // 분/km
        private String formattedPace;   // "4:30"
    }
}
