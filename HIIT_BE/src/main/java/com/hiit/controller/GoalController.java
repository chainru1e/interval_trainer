package com.hiit.controller;

import com.hiit.dto.request.GoalRequest;
import com.hiit.dto.response.GoalResponse;
import com.hiit.service.GoalService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/goals")
@RequiredArgsConstructor
public class GoalController {

    private final GoalService goalService;

    /**
     * 목표 생성
     * POST /api/goals
     */
    @PostMapping
    public ResponseEntity<GoalResponse> createGoal(
            Authentication authentication,
            @Valid @RequestBody GoalRequest request) {

        Long userId = (Long) authentication.getPrincipal();
        GoalResponse response = goalService.createGoal(userId, request);
        return ResponseEntity.ok(response);
    }

    /**
     * 활성 목표 목록 조회
     * GET /api/goals
     */
    @GetMapping
    public ResponseEntity<List<GoalResponse>> getActiveGoals(Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        List<GoalResponse> response = goalService.getActiveGoals(userId);
        return ResponseEntity.ok(response);
    }

    /**
     * 전체 목표 히스토리
     * GET /api/goals/all
     */
    @GetMapping("/all")
    public ResponseEntity<List<GoalResponse>> getAllGoals(Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        List<GoalResponse> response = goalService.getAllGoals(userId);
        return ResponseEntity.ok(response);
    }

    /**
     * 목표 수정
     * PUT /api/goals/{id}
     */
    @PutMapping("/{id}")
    public ResponseEntity<GoalResponse> updateGoal(
            Authentication authentication,
            @PathVariable Long id,
            @Valid @RequestBody GoalRequest request) {

        Long userId = (Long) authentication.getPrincipal();
        GoalResponse response = goalService.updateGoal(userId, id, request);
        return ResponseEntity.ok(response);
    }
}
