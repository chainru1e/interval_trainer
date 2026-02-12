package com.hiit.controller;

import com.hiit.dto.request.WorkoutRequest;
import com.hiit.dto.response.WorkoutResponse;
import com.hiit.service.WorkoutService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.web.PageableDefault;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/workouts")
@RequiredArgsConstructor
public class WorkoutController {

    private final WorkoutService workoutService;

    /**
     * 운동 기록 저장
     * POST /api/workouts
     */
    @PostMapping
    public ResponseEntity<WorkoutResponse> createWorkout(
            Authentication authentication,
            @Valid @RequestBody WorkoutRequest request) {

        Long userId = (Long) authentication.getPrincipal();
        WorkoutResponse response = workoutService.createWorkout(userId, request);
        return ResponseEntity.ok(response);
    }

    /**
     * 내 운동 목록 조회
     * GET /api/workouts
     */
    @GetMapping
    public ResponseEntity<Page<WorkoutResponse>> getMyWorkouts(
            Authentication authentication,
            @PageableDefault(size = 20) Pageable pageable) {

        Long userId = (Long) authentication.getPrincipal();
        Page<WorkoutResponse> response = workoutService.getMyWorkouts(userId, pageable);
        return ResponseEntity.ok(response);
    }

    /**
     * 운동 상세 조회
     * GET /api/workouts/{id}
     */
    @GetMapping("/{id}")
    public ResponseEntity<WorkoutResponse> getWorkout(
            Authentication authentication,
            @PathVariable Long id) {

        Long userId = (Long) authentication.getPrincipal();
        WorkoutResponse response = workoutService.getWorkout(userId, id);
        return ResponseEntity.ok(response);
    }

    /**
     * 운동 삭제
     * DELETE /api/workouts/{id}
     */
    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteWorkout(
            Authentication authentication,
            @PathVariable Long id) {

        Long userId = (Long) authentication.getPrincipal();
        workoutService.deleteWorkout(userId, id);
        return ResponseEntity.noContent().build();
    }
}
