package com.hiit.dto.response;

import com.hiit.entity.Goal;
import lombok.*;

import java.time.LocalDate;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class GoalResponse {

    private Long id;
    private Goal.GoalType type;
    private Goal.GoalPeriod period;

    private Double targetDistance;
    private Integer targetDuration;
    private Integer targetWorkoutCount;

    private Double currentDistance;
    private Integer currentDuration;
    private Integer currentWorkoutCount;

    private Double progressPercent;     // 진행률 (0~100)

    private LocalDate startDate;
    private LocalDate endDate;
    private Boolean isCompleted;

    // Entity -> DTO 변환
    public static GoalResponse from(Goal goal) {
        double progress = calculateProgress(goal);

        return GoalResponse.builder()
                .id(goal.getId())
                .type(goal.getType())
                .period(goal.getPeriod())
                .targetDistance(goal.getTargetDistance())
                .targetDuration(goal.getTargetDuration())
                .targetWorkoutCount(goal.getTargetWorkoutCount())
                .currentDistance(goal.getCurrentDistance())
                .currentDuration(goal.getCurrentDuration())
                .currentWorkoutCount(goal.getCurrentWorkoutCount())
                .progressPercent(progress)
                .startDate(goal.getStartDate())
                .endDate(goal.getEndDate())
                .isCompleted(goal.getIsCompleted())
                .build();
    }

    private static double calculateProgress(Goal goal) {
        return switch (goal.getType()) {
            case DISTANCE -> goal.getTargetDistance() > 0
                    ? Math.min(100, (goal.getCurrentDistance() / goal.getTargetDistance()) * 100)
                    : 0;
            case DURATION -> goal.getTargetDuration() > 0
                    ? Math.min(100, ((double) goal.getCurrentDuration() / goal.getTargetDuration()) * 100)
                    : 0;
            case WORKOUT_COUNT -> goal.getTargetWorkoutCount() > 0
                    ? Math.min(100, ((double) goal.getCurrentWorkoutCount() / goal.getTargetWorkoutCount()) * 100)
                    : 0;
        };
    }
}
