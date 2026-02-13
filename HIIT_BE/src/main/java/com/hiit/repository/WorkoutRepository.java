package com.hiit.repository;

import com.hiit.entity.Workout;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.time.LocalDateTime;
import java.util.List;

@Repository
public interface WorkoutRepository extends JpaRepository<Workout, Long> {

    // 사용자의 운동 목록 (최신순)
    Page<Workout> findByUserIdOrderByStartTimeDesc(Long userId, Pageable pageable);

    // 특정 기간의 운동 목록
    List<Workout> findByUserIdAndStartTimeBetweenOrderByStartTimeDesc(
            Long userId, LocalDateTime start, LocalDateTime end);

    // 총 운동 통계
    @Query("SELECT COUNT(w) FROM Workout w WHERE w.user.id = :userId")
    Long countByUserId(@Param("userId") Long userId);

    @Query("SELECT COALESCE(SUM(w.distance), 0) FROM Workout w WHERE w.user.id = :userId")
    Double sumDistanceByUserId(@Param("userId") Long userId);

    @Query("SELECT COALESCE(SUM(w.duration), 0) FROM Workout w WHERE w.user.id = :userId")
    Long sumDurationByUserId(@Param("userId") Long userId);

    // 특정 기간 통계
    @Query("SELECT COUNT(w) FROM Workout w WHERE w.user.id = :userId AND w.startTime BETWEEN :start AND :end")
    Long countByUserIdAndPeriod(@Param("userId") Long userId,
                                 @Param("start") LocalDateTime start,
                                 @Param("end") LocalDateTime end);

    @Query("SELECT COALESCE(SUM(w.distance), 0) FROM Workout w WHERE w.user.id = :userId AND w.startTime BETWEEN :start AND :end")
    Double sumDistanceByUserIdAndPeriod(@Param("userId") Long userId,
                                         @Param("start") LocalDateTime start,
                                         @Param("end") LocalDateTime end);

    @Query("SELECT COALESCE(SUM(w.duration), 0) FROM Workout w WHERE w.user.id = :userId AND w.startTime BETWEEN :start AND :end")
    Long sumDurationByUserIdAndPeriod(@Param("userId") Long userId,
                                       @Param("start") LocalDateTime start,
                                       @Param("end") LocalDateTime end);

    // 개인 기록 (PB) - 특정 거리 이상 운동 중 최고 페이스
    @Query("SELECT MIN(w.avgPace) FROM Workout w WHERE w.user.id = :userId AND w.distance >= :minDistance")
    Double findBestPaceByUserIdAndMinDistance(@Param("userId") Long userId,
                                               @Param("minDistance") Double minDistance);

    // 소셜 피드: 여러 유저의 운동 기록 (최신순)
    Page<Workout> findByUserIdInOrderByStartTimeDesc(List<Long> userIds, Pageable pageable);
}
