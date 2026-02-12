package com.hiit.repository;

import com.hiit.entity.Goal;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.time.LocalDate;
import java.util.List;
import java.util.Optional;

@Repository
public interface GoalRepository extends JpaRepository<Goal, Long> {

    List<Goal> findByUserIdOrderByCreatedAtDesc(Long userId);

    // 현재 활성화된 목표 (종료일이 오늘 이후)
    List<Goal> findByUserIdAndEndDateGreaterThanEqualOrderByEndDateAsc(Long userId, LocalDate today);

    // 특정 기간 타입의 활성 목표
    Optional<Goal> findByUserIdAndPeriodAndEndDateGreaterThanEqual(
            Long userId, Goal.GoalPeriod period, LocalDate today);
}
