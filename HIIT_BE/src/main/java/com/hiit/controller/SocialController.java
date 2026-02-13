package com.hiit.controller;

import com.hiit.dto.response.SocialFeedResponse;
import com.hiit.service.SocialService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/social")
@RequiredArgsConstructor
public class SocialController {

    private final SocialService socialService;

    /**
     * 소셜 피드: 상호 팔로잉(친구) 유저의 운동 기록
     * GET /api/social/feed?page=0&size=20
     */
    @GetMapping("/feed")
    public ResponseEntity<Page<SocialFeedResponse>> getFeed(
            Authentication authentication,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        Long userId = Long.parseLong(authentication.getName());
        Page<SocialFeedResponse> feed = socialService.getMutualFollowFeed(userId, page, size);
        return ResponseEntity.ok(feed);
    }
}
