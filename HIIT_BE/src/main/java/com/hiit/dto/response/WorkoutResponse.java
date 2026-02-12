package com.hiit.dto.response;

import com.hiit.entity.Lap;
import com.hiit.entity.Workout;
import lombok.*;

import java.time.LocalDateTime;
import java.util.List;
import java.util.stream.Collectors;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class WorkoutResponse {

    private Long id;
    private Workout.WorkoutType type;
    private Workout.DeviceType device;
    private LocalDateTime startTime;
    private LocalDateTime endTime;

    private Double distance;
    private Integer duration;
    private Double avgPace;
    private Integer avgHeartRate;
    private Double calories;

    // 인터벌 설정
    private Integer totalSets;
    private Integer sprintDistance;
    private Integer sprintPaceSeconds;
    private Integer recoveryPaceSeconds;

    // 랩 기록
    private List<LapResponse> laps;

    private LocalDateTime createdAt;

    @Getter @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class LapResponse {
        private Long id;
        private Integer number;
        private Double distance;
        private Integer duration;
        private Double avgPace;
        private Integer avgHeartRate;
        private Lap.LapType type;
    }

    // Entity -> DTO 변환
    public static WorkoutResponse from(Workout workout) {
        return WorkoutResponse.builder()
                .id(workout.getId())
                .type(workout.getType())
                .device(workout.getDevice())
                .startTime(workout.getStartTime())
                .endTime(workout.getEndTime())
                .distance(workout.getDistance())
                .duration(workout.getDuration())
                .avgPace(workout.getAvgPace())
                .avgHeartRate(workout.getAvgHeartRate())
                .calories(workout.getCalories())
                .totalSets(workout.getTotalSets())
                .sprintDistance(workout.getSprintDistance())
                .sprintPaceSeconds(workout.getSprintPaceSeconds())
                .recoveryPaceSeconds(workout.getRecoveryPaceSeconds())
                .laps(workout.getLaps().stream()
                        .map(lap -> LapResponse.builder()
                                .id(lap.getId())
                                .number(lap.getNumber())
                                .distance(lap.getDistance())
                                .duration(lap.getDuration())
                                .avgPace(lap.getAvgPace())
                                .avgHeartRate(lap.getAvgHeartRate())
                                .type(lap.getType())
                                .build())
                        .collect(Collectors.toList()))
                .createdAt(workout.getCreatedAt())
                .build();
    }
}
