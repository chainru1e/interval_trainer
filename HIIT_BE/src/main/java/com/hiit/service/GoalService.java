package com.hiit.service;

import com.hiit.dto.request.GoalRequest;
import com.hiit.dto.response.GoalResponse;
import com.hiit.entity.Goal;
import com.hiit.entity.User;
import com.hiit.entity.Workout;
import com.hiit.exception.AccessDeniedException;
import com.hiit.exception.EntityNotFoundException;
import com.hiit.repository.GoalRepository;
import com.hiit.repository.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.DayOfWeek;
import java.time.LocalDate;
import java.time.temporal.TemporalAdjusters;
import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
public class GoalService {

    private final GoalRepository goalRepository;
    private final UserRepository userRepository;

    /**
     * 목표 생성
     */
    @Transactional
    public GoalResponse createGoal(Long userId, GoalRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new EntityNotFoundException("User", userId));

        LocalDate today = LocalDate.now();
        LocalDate startDate;
        LocalDate endDate;

        // 기간에 따라 시작일/종료일 설정
        switch (request.getPeriod()) {
            case DAILY -> {
                startDate = today;
                endDate = today;
            }
            case WEEKLY -> {
                startDate = today.with(TemporalAdjusters.previousOrSame(DayOfWeek.MONDAY));
                endDate = today.with(TemporalAdjusters.nextOrSame(DayOfWeek.SUNDAY));
            }
            case MONTHLY -> {
                startDate = today.with(TemporalAdjusters.firstDayOfMonth());
                endDate = today.with(TemporalAdjusters.lastDayOfMonth());
            }
            default -> throw new IllegalArgumentException("유효하지 않은 목표 기간입니다");
        }

        Goal goal = Goal.builder()
                .user(user)
                .type(request.getType())
                .period(request.getPeriod())
                .targetDistance(request.getTargetDistance())
                .targetDuration(request.getTargetDuration())
                .targetWorkoutCount(request.getTargetWorkoutCount())
                .startDate(startDate)
                .endDate(endDate)
                .build();

        Goal saved = goalRepository.save(goal);
        return GoalResponse.from(saved);
    }

    /**
     * 현재 활성 목표 목록
     */
    @Transactional(readOnly = true)
    public List<GoalResponse> getActiveGoals(Long userId) {
        LocalDate today = LocalDate.now();
        return goalRepository.findByUserIdAndEndDateGreaterThanEqualOrderByEndDateAsc(userId, today)
                .stream()
                .map(GoalResponse::from)
                .collect(Collectors.toList());
    }

    /**
     * 전체 목표 목록
     */
    @Transactional(readOnly = true)
    public List<GoalResponse> getAllGoals(Long userId) {
        return goalRepository.findByUserIdOrderByCreatedAtDesc(userId)
                .stream()
                .map(GoalResponse::from)
                .collect(Collectors.toList());
    }

    /**
     * 목표 수정
     */
    @Transactional
    public GoalResponse updateGoal(Long userId, Long goalId, GoalRequest request) {
        Goal goal = goalRepository.findById(goalId)
                .orElseThrow(() -> new EntityNotFoundException("Goal", goalId));

        if (!goal.getUser().getId().equals(userId)) {
            throw new AccessDeniedException();
        }

        goal.setTargetDistance(request.getTargetDistance());
        goal.setTargetDuration(request.getTargetDuration());
        goal.setTargetWorkoutCount(request.getTargetWorkoutCount());

        return GoalResponse.from(goal);
    }

    /**
     * 운동 완료 시 목표 진행률 업데이트
     */
    @Transactional
    public void updateGoalProgress(Long userId, Workout workout) {
        LocalDate today = LocalDate.now();
        List<Goal> activeGoals = goalRepository
                .findByUserIdAndEndDateGreaterThanEqualOrderByEndDateAsc(userId, today);

        for (Goal goal : activeGoals) {
            // 운동 날짜가 목표 기간 내인지 확인
            LocalDate workoutDate = workout.getStartTime().toLocalDate();
            if (workoutDate.isBefore(goal.getStartDate()) || workoutDate.isAfter(goal.getEndDate())) {
                continue;
            }

            switch (goal.getType()) {
                case DISTANCE -> {
                    double newDistance = goal.getCurrentDistance() + workout.getDistance();
                    goal.setCurrentDistance(newDistance);
                    if (newDistance >= goal.getTargetDistance()) {
                        goal.setIsCompleted(true);
                    }
                }
                case DURATION -> {
                    int newDuration = goal.getCurrentDuration() + workout.getDuration();
                    goal.setCurrentDuration(newDuration);
                    if (newDuration >= goal.getTargetDuration()) {
                        goal.setIsCompleted(true);
                    }
                }
                case WORKOUT_COUNT -> {
                    int newCount = goal.getCurrentWorkoutCount() + 1;
                    goal.setCurrentWorkoutCount(newCount);
                    if (newCount >= goal.getTargetWorkoutCount()) {
                        goal.setIsCompleted(true);
                    }
                }
            }
        }
    }
}
