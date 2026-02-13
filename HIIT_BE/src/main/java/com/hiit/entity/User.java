package com.hiit.entity;

import jakarta.persistence.*;
import lombok.*;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Entity
@Table(name = "users", uniqueConstraints = {
    @UniqueConstraint(columnNames = {"authProvider", "providerId"})
})
@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class User {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    // --- 레거시: 기존 Apple 전용 필드 (하위 호환) ---
    @Column(unique = true)
    private String appleId;

    // --- 소셜 로그인 공통 필드 ---
    @Column(length = 20, nullable = false)
    @Builder.Default
    private String authProvider = "APPLE";  // APPLE, NAVER, KAKAO, GOOGLE

    @Column(nullable = false)
    private String providerId;  // 각 provider의 고유 사용자 ID

    @Column(length = 255)
    private String email;

    @Column(length = 50)
    private String nickname;

    @Column(length = 255)
    private String profileImageUrl;

    // --- 소셜 기능 ---
    @Column(nullable = false)
    @Builder.Default
    private Boolean isWorkoutVisible = true;  // 소셜 피드에 운동 공개 여부

    @Column(nullable = false)
    private LocalDateTime createdAt;

    private LocalDateTime updatedAt;

    // 운동 기록들
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Workout> workouts = new ArrayList<>();

    // 목표들
    @OneToMany(mappedBy = "user", cascade = CascadeType.ALL, orphanRemoval = true)
    @Builder.Default
    private List<Goal> goals = new ArrayList<>();

    @PrePersist
    protected void onCreate() {
        createdAt = LocalDateTime.now();
        // 레거시 호환: Apple 로그인 시 appleId도 채워줌
        if ("APPLE".equals(authProvider) && appleId == null) {
            appleId = providerId;
        }
    }

    @PreUpdate
    protected void onUpdate() {
        updatedAt = LocalDateTime.now();
    }
}
