package com.hiit.repository;

import com.hiit.entity.Follow;
import com.hiit.entity.User;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface FollowRepository extends JpaRepository<Follow, Long> {

    // 팔로우 관계 확인
    Optional<Follow> findByFollowerIdAndFollowingId(Long followerId, Long followingId);

    boolean existsByFollowerIdAndFollowingId(Long followerId, Long followingId);

    // 팔로워 목록 (나를 팔로우하는 사람들)
    Page<Follow> findByFollowingIdOrderByCreatedAtDesc(Long followingId, Pageable pageable);

    // 팔로잉 목록 (내가 팔로우하는 사람들)
    Page<Follow> findByFollowerIdOrderByCreatedAtDesc(Long followerId, Pageable pageable);

    // 팔로워/팔로잉 수
    Long countByFollowingId(Long followingId);
    Long countByFollowerId(Long followerId);

    // 팔로우 취소
    void deleteByFollowerIdAndFollowingId(Long followerId, Long followingId);

    // 상호 팔로잉 (mutual follow = 친구) 목록
    @Query("SELECT f1.following FROM Follow f1 " +
           "WHERE f1.follower.id = :userId " +
           "AND EXISTS (SELECT 1 FROM Follow f2 WHERE f2.follower = f1.following AND f2.following = f1.follower)")
    List<User> findMutualFollows(@Param("userId") Long userId);
}
