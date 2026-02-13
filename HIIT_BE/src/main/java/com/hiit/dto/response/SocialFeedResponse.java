package com.hiit.dto.response;

import com.hiit.entity.Workout;
import lombok.*;

import java.time.format.DateTimeFormatter;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SocialFeedResponse {

    private Long workoutId;
    private SocialUserInfo user;
    private String workoutType;
    private String device;
    private String startTime;
    private Double distance;      // meters
    private Integer duration;     // seconds
    private Double avgPace;       // min/km
    private Integer avgHeartRate;
    private Double calories;
    private Integer totalSets;

    @Getter @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class SocialUserInfo {
        private Long id;
        private String nickname;
        private String profileImageUrl;
    }

    public static SocialFeedResponse from(Workout workout) {
        return SocialFeedResponse.builder()
                .workoutId(workout.getId())
                .user(SocialUserInfo.builder()
                        .id(workout.getUser().getId())
                        .nickname(workout.getUser().getNickname())
                        .profileImageUrl(workout.getUser().getProfileImageUrl())
                        .build())
                .workoutType(workout.getType().name())
                .device(workout.getDevice().name())
                .startTime(workout.getStartTime().format(DateTimeFormatter.ISO_LOCAL_DATE_TIME))
                .distance(workout.getDistance())
                .duration(workout.getDuration())
                .avgPace(workout.getAvgPace())
                .avgHeartRate(workout.getAvgHeartRate())
                .calories(workout.getCalories())
                .totalSets(workout.getTotalSets())
                .build();
    }
}
