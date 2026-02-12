package com.hiit.dto.request;

import com.hiit.entity.Lap;
import com.hiit.entity.Workout;
import jakarta.validation.constraints.NotNull;
import lombok.*;

import java.time.LocalDateTime;
import java.util.List;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class WorkoutRequest {

    @NotNull(message = "운동 타입은 필수입니다")
    private Workout.WorkoutType type;

    @NotNull(message = "기기 타입은 필수입니다")
    private Workout.DeviceType device;

    @NotNull(message = "시작 시간은 필수입니다")
    private LocalDateTime startTime;

    @NotNull(message = "종료 시간은 필수입니다")
    private LocalDateTime endTime;

    private Double distance;        // 미터
    private Integer duration;       // 초
    private Double avgPace;         // 분/km
    private Integer avgHeartRate;   // bpm
    private Double calories;        // kcal

    // 인터벌 설정 (옵션)
    private Integer totalSets;
    private Integer sprintDistance;
    private Integer sprintPaceSeconds;
    private Integer recoveryPaceSeconds;

    // 랩 기록
    private List<LapRequest> laps;

    @Getter @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class LapRequest {
        private Integer number;
        private Double distance;
        private Integer duration;
        private Double avgPace;
        private Integer avgHeartRate;
        private Lap.LapType type;
    }
}
