package com.hiit.repository;

import com.hiit.entity.Lap;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface LapRepository extends JpaRepository<Lap, Long> {

    List<Lap> findByWorkoutIdOrderByNumberAsc(Long workoutId);

    void deleteByWorkoutId(Long workoutId);
}
