package com.hiit.controller;

import com.hiit.dto.response.StatsResponse;
import com.hiit.service.StatsService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.Authentication;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/stats")
@RequiredArgsConstructor
public class StatsController {

    private final StatsService statsService;

    /**
     * 전체 통계
     * GET /api/stats/summary
     */
    @GetMapping("/summary")
    public ResponseEntity<StatsResponse> getSummary(Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        StatsResponse response = statsService.getSummary(userId);
        return ResponseEntity.ok(response);
    }

    /**
     * 주간 통계
     * GET /api/stats/weekly
     */
    @GetMapping("/weekly")
    public ResponseEntity<StatsResponse> getWeeklyStats(Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        StatsResponse response = statsService.getWeeklyStats(userId);
        return ResponseEntity.ok(response);
    }

    /**
     * 월간 통계
     * GET /api/stats/monthly
     */
    @GetMapping("/monthly")
    public ResponseEntity<StatsResponse> getMonthlyStats(Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        StatsResponse response = statsService.getMonthlyStats(userId);
        return ResponseEntity.ok(response);
    }

    /**
     * 개인 기록 (PB)
     * GET /api/stats/records
     */
    @GetMapping("/records")
    public ResponseEntity<List<StatsResponse.PersonalRecord>> getPersonalRecords(
            Authentication authentication) {
        Long userId = (Long) authentication.getPrincipal();
        List<StatsResponse.PersonalRecord> response = statsService.getPersonalRecords(userId);
        return ResponseEntity.ok(response);
    }
}
