package com.hiit.dto.request;

import com.hiit.entity.Goal;
import jakarta.validation.constraints.NotNull;
import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class GoalRequest {

    @NotNull(message = "목표 타입은 필수입니다")
    private Goal.GoalType type;

    @NotNull(message = "목표 기간은 필수입니다")
    private Goal.GoalPeriod period;

    private Double targetDistance;      // 목표 거리 (미터)
    private Integer targetDuration;     // 목표 시간 (초)
    private Integer targetWorkoutCount; // 목표 운동 횟수
}
