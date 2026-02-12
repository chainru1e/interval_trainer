package com.hiit.controller;

import com.hiit.dto.response.FollowCountResponse;
import com.hiit.dto.response.FollowResponse;
import com.hiit.service.FollowService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/follows")
@RequiredArgsConstructor
public class FollowController {

    private final FollowService followService;

    /**
     * 팔로우
     * POST /api/follows/{userId}
     */
    @PostMapping("/{userId}")
    public ResponseEntity<Void> follow(
            Authentication authentication,
            @PathVariable Long userId) {

        Long myId = (Long) authentication.getPrincipal();
        followService.follow(myId, userId);
        return ResponseEntity.ok().build();
    }

    /**
     * 언팔로우
     * DELETE /api/follows/{userId}
     */
    @DeleteMapping("/{userId}")
    public ResponseEntity<Void> unfollow(
            Authentication authentication,
            @PathVariable Long userId) {

        Long myId = (Long) authentication.getPrincipal();
        followService.unfollow(myId, userId);
        return ResponseEntity.noContent().build();
    }

    /**
     * 내 팔로워 목록
     * GET /api/follows/followers
     */
    @GetMapping("/followers")
    public ResponseEntity<Page<FollowResponse>> getFollowers(
            Authentication authentication,
            @PageableDefault(size = 20) Pageable pageable) {

        Long myId = (Long) authentication.getPrincipal();
        return ResponseEntity.ok(followService.getFollowers(myId, pageable));
    }

    /**
     * 내 팔로잉 목록
     * GET /api/follows/following
     */
    @GetMapping("/following")
    public ResponseEntity<Page<FollowResponse>> getFollowing(
            Authentication authentication,
            @PageableDefault(size = 20) Pageable pageable) {

        Long myId = (Long) authentication.getPrincipal();
        return ResponseEntity.ok(followService.getFollowing(myId, pageable));
    }

    /**
     * 내 팔로워/팔로잉 수
     * GET /api/follows/count
     */
    @GetMapping("/count")
    public ResponseEntity<FollowCountResponse> getFollowCounts(
            Authentication authentication) {

        Long myId = (Long) authentication.getPrincipal();
        return ResponseEntity.ok(followService.getFollowCounts(myId));
    }

    /**
     * 팔로우 여부 확인
     * GET /api/follows/status/{userId}
     */
    @GetMapping("/status/{userId}")
    public ResponseEntity<Map<String, Boolean>> isFollowing(
            Authentication authentication,
            @PathVariable Long userId) {

        Long myId = (Long) authentication.getPrincipal();
        boolean following = followService.isFollowing(myId, userId);
        return ResponseEntity.ok(Map.of("isFollowing", following));
    }
}
