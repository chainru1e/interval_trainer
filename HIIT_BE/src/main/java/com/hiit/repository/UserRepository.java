package com.hiit.repository;

import com.hiit.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    // 레거시: Apple 전용
    Optional<User> findByAppleId(String appleId);
    boolean existsByAppleId(String appleId);

    // 소셜 로그인 공통: provider + providerId로 조회
    Optional<User> findByAuthProviderAndProviderId(String authProvider, String providerId);
    boolean existsByAuthProviderAndProviderId(String authProvider, String providerId);

    Optional<User> findByNickname(String nickname);
}
