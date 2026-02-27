package com.hiit.event;

import com.hiit.entity.Workout;
import lombok.AllArgsConstructor;
import lombok.Getter;

@Getter
@AllArgsConstructor
public class WorkoutCompletedEvent {
    private final Long userId;
    private final Workout workout;
}
