package com.hiit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "workouts")
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Workout {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private WorkoutType type;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private DeviceType device;

    @Column(nullable = false)
    private LocalDateTime startTime;

    @Column(nullable = false)
    private LocalDateTime endTime;

    // 운동 통계
    private Double distance;        // 미터 단위
    private Integer duration;       // 초 단위
    private Double avgPace;         // 분/km
    private Integer avgHeartRate;   // bpm
    private Double calories;        // kcal

    // 인터벌 설정 (인터벌 운동인 경우)
    private Integer totalSets;
    private Integer sprintDistance;
    private Integer sprintPaceSeconds;
    private Integer recoveryPaceSeconds;

    // 랩 기록들
    @OneToMany(mappedBy = "workout", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Lap> laps = new ArrayList<>();

    @Column(nullable = false)
    private LocalDateTime createdAt;

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
    }

    // 헬퍼 메서드: 랩 추가
    public void addLap(Lap lap) {
        laps.add(lap);
        lap.setWorkout(this);
    }

    public enum WorkoutType {
        BASIC,          // 야외 러닝
        TREADMILL,      // 트레드밀
        TRACK,          // 트랙 러닝
        INTERVAL_TRACK  // 인터벌 트랙
    }

    public enum DeviceType {
        WATCH,
        IPHONE
    }
}
