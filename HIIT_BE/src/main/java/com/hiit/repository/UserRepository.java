package com.hiit.repository;

import com.hiit.entity.User;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.Optional;

@Repository
public interface UserRepository extends JpaRepository<User, Long> {

    Optional<User> findByAppleId(String appleId);

    boolean existsByAppleId(String appleId);

    Optional<User> findByNickname(String nickname);
}
