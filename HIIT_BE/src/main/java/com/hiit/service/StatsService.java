package com.hiit.service;

import com.hiit.dto.response.StatsResponse;
import com.hiit.repository.WorkoutRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.time.LocalTime;
import java.time.temporal.TemporalAdjusters;
import java.util.ArrayList;
import java.util.List;

@Service
@RequiredArgsConstructor
public class StatsService {

    private final WorkoutRepository workoutRepository;

    /**
     * 전체 통계
     */
    @Transactional(readOnly = true)
    public StatsResponse getSummary(Long userId) {
        Long totalWorkouts = workoutRepository.countByUserId(userId);
        Double totalDistance = workoutRepository.sumDistanceByUserId(userId);
        Long totalDuration = workoutRepository.sumDurationByUserId(userId);

        double avgPace = 0;
        if (totalDistance != null && totalDistance > 0 && totalDuration != null && totalDuration > 0) {
            // 평균 페이스 계산: (총 시간(분)) / (총 거리(km))
            avgPace = (totalDuration / 60.0) / (totalDistance / 1000.0);
        }

        return StatsResponse.builder()
                .totalWorkouts(totalWorkouts)
                .totalDistance(totalDistance != null ? totalDistance : 0.0)
                .totalDuration(totalDuration != null ? totalDuration : 0L)
                .avgPace(avgPace)
                .build();
    }

    /**
     * 주간 통계 (이번 주 월요일 ~ 일요일)
     */
    @Transactional(readOnly = true)
    public StatsResponse getWeeklyStats(Long userId) {
        LocalDate today = LocalDate.now();
        LocalDate monday = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
        LocalDate sunday = today.with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY));

        LocalDateTime start = monday.atStartOfDay();
        LocalDateTime end = sunday.atTime(LocalTime.MAX);

        return getStatsForPeriod(userId, start, end);
    }

    /**
     * 월간 통계 (이번 달 1일 ~ 말일)
     */
    @Transactional(readOnly = true)
    public StatsResponse getMonthlyStats(Long userId) {
        LocalDate today = LocalDate.now();
        LocalDate firstDay = today.with(TemporalAdjusters.firstDayOfMonth());
        LocalDate lastDay = today.with(TemporalAdjusters.lastDayOfMonth());

        LocalDateTime start = firstDay.atStartOfDay();
        LocalDateTime end = lastDay.atTime(LocalTime.MAX);

        return getStatsForPeriod(userId, start, end);
    }

    /**
     * 개인 기록 (PB)
     */
    @Transactional(readOnly = true)
    public List<StatsResponse.PersonalRecord> getPersonalRecords(Long userId) {
        List<StatsResponse.PersonalRecord> records = new ArrayList<>();

        // 1km PB
        Double best1km = workoutRepository.findBestPaceByUserIdAndMinDistance(userId, 1000.0);
        if (best1km != null) {
            records.add(createRecord("1km", best1km));
        }

        // 5km PB
        Double best5km = workoutRepository.findBestPaceByUserIdAndMinDistance(userId, 5000.0);
        if (best5km != null) {
            records.add(createRecord("5km", best5km));
        }

        // 10km PB
        Double best10km = workoutRepository.findBestPaceByUserIdAndMinDistance(userId, 10000.0);
        if (best10km != null) {
            records.add(createRecord("10km", best10km));
        }

        // 하프마라톤 PB
        Double bestHalf = workoutRepository.findBestPaceByUserIdAndMinDistance(userId, 21097.5);
        if (bestHalf != null) {
            records.add(createRecord("half", bestHalf));
        }

        // 풀마라톤 PB
        Double bestFull = workoutRepository.findBestPaceByUserIdAndMinDistance(userId, 42195.0);
        if (bestFull != null) {
            records.add(createRecord("full", bestFull));
        }

        return records;
    }

    // 특정 기간의 통계
    private StatsResponse getStatsForPeriod(Long userId, LocalDateTime start, LocalDateTime end) {
        // 전체 통계도 함께 조회
        Long totalWorkouts = workoutRepository.countByUserId(userId);
        Double totalDistance = workoutRepository.sumDistanceByUserId(userId);
        Long totalDuration = workoutRepository.sumDurationByUserId(userId);

        // 기간별 통계
        Long periodWorkouts = workoutRepository.countByUserIdAndPeriod(userId, start, end);
        Double periodDistance = workoutRepository.sumDistanceByUserIdAndPeriod(userId, start, end);
        Long periodDuration = workoutRepository.sumDurationByUserIdAndPeriod(userId, start, end);

        double avgPace = 0;
        if (totalDistance != null && totalDistance > 0 && totalDuration != null && totalDuration > 0) {
            avgPace = (totalDuration / 60.0) / (totalDistance / 1000.0);
        }

        return StatsResponse.builder()
                .totalWorkouts(totalWorkouts)
                .totalDistance(totalDistance != null ? totalDistance : 0.0)
                .totalDuration(totalDuration != null ? totalDuration : 0L)
                .avgPace(avgPace)
                .periodWorkouts(periodWorkouts)
                .periodDistance(periodDistance != null ? periodDistance : 0.0)
                .periodDuration(periodDuration != null ? periodDuration : 0L)
                .build();
    }

    // PersonalRecord 생성 헬퍼
    private StatsResponse.PersonalRecord createRecord(String distance, Double pace) {
        int minutes = (int) Math.floor(pace);
        int seconds = (int) Math.round((pace - minutes) * 60);
        String formatted = String.format("%d:%02d", minutes, seconds);

        return StatsResponse.PersonalRecord.builder()
                .distance(distance)
                .bestPace(pace)
                .formattedPace(formatted)
                .build();
    }
}
