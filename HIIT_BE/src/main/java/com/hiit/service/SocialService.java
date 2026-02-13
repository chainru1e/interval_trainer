package com.hiit.service;

import com.hiit.dto.response.SocialFeedResponse;
import com.hiit.entity.User;
import com.hiit.entity.Workout;
import com.hiit.repository.FollowRepository;
import com.hiit.repository.WorkoutRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class SocialService {

    private final FollowRepository followRepository;
    private final WorkoutRepository workoutRepository;

    /**
     * 상호 팔로잉(친구) 유저의 운동 기록 피드
     * - isWorkoutVisible = true인 유저만
     */
    @Transactional(readOnly = true)
    public Page<SocialFeedResponse> getMutualFollowFeed(Long userId, int page, int size) {
        // 1. 상호 팔로잉 유저 목록
        List<User> mutualFollows = followRepository.findMutualFollows(userId);

        // 2. 공개 설정한 유저만 필터
        List<Long> visibleUserIds = mutualFollows.stream()
                .filter(User::getIsWorkoutVisible)
                .map(User::getId)
                .collect(Collectors.toList());

        if (visibleUserIds.isEmpty()) {
            return Page.empty();
        }

        // 3. 해당 유저들의 운동 기록 조회 (최신순)
        Pageable pageable = PageRequest.of(page, size);
        Page<Workout> workouts = workoutRepository.findByUserIdInOrderByStartTimeDesc(visibleUserIds, pageable);

        // 4. DTO 변환
        List<SocialFeedResponse> feedItems = workouts.getContent().stream()
                .map(SocialFeedResponse::from)
                .collect(Collectors.toList());

        return new PageImpl<>(feedItems, pageable, workouts.getTotalElements());
    }
}
