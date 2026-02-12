package com.hiit.entity;

import jakarta.persistence.*;
import lombok.*;

@Entity
@Table(name = "laps")
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Lap {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "workout_id", nullable = false)
    private Workout workout;

    @Column(nullable = false)
    private Integer number;         // 랩 번호

    private Double distance;        // 미터 단위
    private Integer duration;       // 초 단위
    private Double avgPace;         // 분/km
    private Integer avgHeartRate;   // bpm

    @Enumerated(EnumType.STRING)
    private LapType type;

    public enum LapType {
        NORMAL,     // 일반 랩
        SPRINT,     // 질주 랩
        RECOVERY    // 회복 랩
    }
}
