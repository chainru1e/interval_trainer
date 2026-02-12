package com.hiit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDate;
import java.time.LocalDateTime;

@Entity
@Table(name = "goals")
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Goal {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private GoalType type;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private GoalPeriod period;

    private Double targetDistance;      // 목표 거리 (미터)
    private Integer targetDuration;     // 목표 시간 (초)
    private Integer targetWorkoutCount; // 목표 운동 횟수

    private Double currentDistance;     // 현재 달성 거리
    private Integer currentDuration;    // 현재 달성 시간
    private Integer currentWorkoutCount;// 현재 운동 횟수

    private LocalDate startDate;        // 목표 시작일
    private LocalDate endDate;          // 목표 종료일

    private Boolean isCompleted;        // 달성 여부

    @Column(nullable = false)
    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        isCompleted = false;
        currentDistance = 0.0;
        currentDuration = 0;
        currentWorkoutCount = 0;
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }

    public enum GoalType {
        DISTANCE,       // 거리 목표
        DURATION,       // 시간 목표
        WORKOUT_COUNT   // 운동 횟수 목표
    }

    public enum GoalPeriod {
        DAILY,
        WEEKLY,
        MONTHLY
    }
}
