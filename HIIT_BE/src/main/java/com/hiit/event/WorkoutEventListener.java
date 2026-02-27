package com.hiit.event;

import com.hiit.dto.event.SocialFeedEvent;
import com.hiit.dto.response.SocialFeedResponse;
import com.hiit.entity.User;
import com.hiit.entity.Workout;
import com.hiit.repository.FollowRepository;
import com.hiit.service.SseEmitterService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.context.event.EventListener;
import org.springframework.scheduling.annotation.Async;
import org.springframework.stereotype.Component;

import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Component
@RequiredArgsConstructor
public class WorkoutEventListener {

    private final FollowRepository followRepository;
    private final SseEmitterService sseEmitterService;

    @Async
    @EventListener
    public void handleWorkoutCompleted(WorkoutCompletedEvent event) {
        Workout workout = event.getWorkout();
        User author = workout.getUser();

        if (!Boolean.TRUE.equals(author.getIsWorkoutVisible())) {
            return;
        }

        List<User> mutualFollows = followRepository.findMutualFollows(event.getUserId());
        if (mutualFollows.isEmpty()) {
            return;
        }

        List<Long> followerIds = mutualFollows.stream()
                .map(User::getId)
                .toList();

        SocialFeedEvent feedEvent = SocialFeedEvent.builder()
                .eventType("NEW_WORKOUT")
                .workoutId(workout.getId())
                .data(SocialFeedResponse.from(workout))
                .timestamp(LocalDateTime.now())
                .build();

        sseEmitterService.sendToUsers(followerIds, feedEvent);

        log.info("[SSE] 운동 완료 이벤트 전송: 유저 {} → 팔로워 {}명", event.getUserId(), followerIds.size());
    }
}
