package com.hiit.service;

import com.hiit.dto.request.WorkoutRequest;
import com.hiit.dto.response.WorkoutResponse;
import com.hiit.entity.Lap;
import com.hiit.entity.User;
import com.hiit.entity.Workout;
import com.hiit.exception.AccessDeniedException;
import com.hiit.exception.EntityNotFoundException;
import com.hiit.repository.UserRepository;
import com.hiit.repository.WorkoutRepository;
import com.hiit.event.WorkoutCompletedEvent;
import lombok.RequiredArgsConstructor;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class WorkoutService {

    private final WorkoutRepository workoutRepository;
    private final UserRepository userRepository;
    private final GoalService goalService;
    private final ApplicationEventPublisher eventPublisher;

    /**
     * 운동 기록 저장
     */
    @Transactional
    public WorkoutResponse createWorkout(Long userId, WorkoutRequest request) {
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new EntityNotFoundException("User", userId));

        Workout workout = Workout.builder()
                .user(user)
                .type(request.getType())
                .device(request.getDevice())
                .startTime(request.getStartTime())
                .endTime(request.getEndTime())
                .distance(request.getDistance())
                .duration(request.getDuration())
                .avgPace(request.getAvgPace())
                .avgHeartRate(request.getAvgHeartRate())
                .calories(request.getCalories())
                .totalSets(request.getTotalSets())
                .sprintDistance(request.getSprintDistance())
                .sprintPaceSeconds(request.getSprintPaceSeconds())
                .recoveryPaceSeconds(request.getRecoveryPaceSeconds())
                .build();

        // 랩 기록 추가
        if (request.getLaps() != null) {
            for (WorkoutRequest.LapRequest lapReq : request.getLaps()) {
                Lap lap = Lap.builder()
                        .number(lapReq.getNumber())
                        .distance(lapReq.getDistance())
                        .duration(lapReq.getDuration())
                        .avgPace(lapReq.getAvgPace())
                        .avgHeartRate(lapReq.getAvgHeartRate())
                        .type(lapReq.getType())
                        .build();
                workout.addLap(lap);
            }
        }

        Workout saved = workoutRepository.save(workout);

        // 목표 진행률 업데이트
        goalService.updateGoalProgress(userId, saved);

        // SSE: 상호 팔로워에게 실시간 피드 이벤트 발행
        eventPublisher.publishEvent(new WorkoutCompletedEvent(userId, saved));

        return WorkoutResponse.from(saved);
    }

    /**
     * 내 운동 목록 조회
     */
    @Transactional(readOnly = true)
    public Page<WorkoutResponse> getMyWorkouts(Long userId, Pageable pageable) {
        return workoutRepository.findByUserIdOrderByStartTimeDesc(userId, pageable)
                .map(WorkoutResponse::from);
    }

    /**
     * 운동 상세 조회
     */
    @Transactional(readOnly = true)
    public WorkoutResponse getWorkout(Long userId, Long workoutId) {
        Workout workout = workoutRepository.findById(workoutId)
                .orElseThrow(() -> new EntityNotFoundException("Workout", workoutId));

        // 본인 운동만 조회 가능
        if (!workout.getUser().getId().equals(userId)) {
            throw new AccessDeniedException();
        }

        return WorkoutResponse.from(workout);
    }

    /**
     * 운동 삭제
     */
    @Transactional
    public void deleteWorkout(Long userId, Long workoutId) {
        Workout workout = workoutRepository.findById(workoutId)
                .orElseThrow(() -> new EntityNotFoundException("Workout", workoutId));

        // 본인 운동만 삭제 가능
        if (!workout.getUser().getId().equals(userId)) {
            throw new AccessDeniedException();
        }

        workoutRepository.delete(workout);
    }
}
