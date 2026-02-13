package com.hiit.controller;

import com.hiit.dto.response.UserProfileResponse;
import com.hiit.entity.User;
import com.hiit.exception.EntityNotFoundException;
import com.hiit.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserRepository userRepository;

    /**
     * 내 프로필 조회
     * GET /api/users/me/profile
     */
    @GetMapping("/me/profile")
    public ResponseEntity<UserProfileResponse> getMyProfile(Authentication authentication) {
        Long userId = Long.parseLong(authentication.getName());
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new EntityNotFoundException("User", userId));

        return ResponseEntity.ok(UserProfileResponse.from(user));
    }

    /**
     * 운동 기록 공개 여부 토글
     * PUT /api/users/me/visibility
     * Body: { "visible": true/false }
     */
    @PutMapping("/me/visibility")
    public ResponseEntity<Map<String, Boolean>> toggleVisibility(
            Authentication authentication,
            @RequestBody Map<String, Boolean> body) {
        Long userId = Long.parseLong(authentication.getName());
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new EntityNotFoundException("User", userId));

        Boolean visible = body.get("visible");
        if (visible != null) {
            user.setIsWorkoutVisible(visible);
            userRepository.save(user);
        }

        return ResponseEntity.ok(Map.of("isWorkoutVisible", user.getIsWorkoutVisible()));
    }
}
