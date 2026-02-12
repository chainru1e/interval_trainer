package com.hiit.service;

import com.hiit.dto.response.FollowCountResponse;
import com.hiit.dto.response.FollowResponse;
import com.hiit.entity.Follow;
import com.hiit.entity.User;
import com.hiit.exception.DuplicateFollowException;
import com.hiit.exception.EntityNotFoundException;
import com.hiit.repository.FollowRepository;
import com.hiit.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class FollowService {

    private final FollowRepository followRepository;
    private final UserRepository userRepository;

    /**
     * 팔로우
     */
    @Transactional
    public void follow(Long userId, Long targetUserId) {
        if (userId.equals(targetUserId)) {
            throw new IllegalArgumentException("자기 자신을 팔로우할 수 없습니다");
        }

        if (followRepository.existsByFollowerIdAndFollowingId(userId, targetUserId)) {
            throw new DuplicateFollowException();
        }

        User follower = userRepository.findById(userId)
                .orElseThrow(() -> new EntityNotFoundException("User", userId));
        User following = userRepository.findById(targetUserId)
                .orElseThrow(() -> new EntityNotFoundException("User", targetUserId));

        Follow follow = Follow.builder()
                .follower(follower)
                .following(following)
                .build();

        followRepository.save(follow);
    }

    /**
     * 언팔로우
     */
    @Transactional
    public void unfollow(Long userId, Long targetUserId) {
        followRepository.findByFollowerIdAndFollowingId(userId, targetUserId)
                .orElseThrow(() -> new EntityNotFoundException("팔로우 관계를 찾을 수 없습니다"));

        followRepository.deleteByFollowerIdAndFollowingId(userId, targetUserId);
    }

    /**
     * 팔로워 목록 (나를 팔로우하는 사람들)
     */
    @Transactional(readOnly = true)
    public Page<FollowResponse> getFollowers(Long userId, Pageable pageable) {
        return followRepository.findByFollowingIdOrderByCreatedAtDesc(userId, pageable)
                .map(FollowResponse::fromFollower);
    }

    /**
     * 팔로잉 목록 (내가 팔로우하는 사람들)
     */
    @Transactional(readOnly = true)
    public Page<FollowResponse> getFollowing(Long userId, Pageable pageable) {
        return followRepository.findByFollowerIdOrderByCreatedAtDesc(userId, pageable)
                .map(FollowResponse::fromFollowing);
    }

    /**
     * 팔로워/팔로잉 수
     */
    @Transactional(readOnly = true)
    public FollowCountResponse getFollowCounts(Long userId) {
        Long followerCount = followRepository.countByFollowingId(userId);
        Long followingCount = followRepository.countByFollowerId(userId);

        return FollowCountResponse.builder()
                .followerCount(followerCount)
                .followingCount(followingCount)
                .build();
    }

    /**
     * 팔로우 여부 확인
     */
    @Transactional(readOnly = true)
    public boolean isFollowing(Long userId, Long targetUserId) {
        return followRepository.existsByFollowerIdAndFollowingId(userId, targetUserId);
    }
}
