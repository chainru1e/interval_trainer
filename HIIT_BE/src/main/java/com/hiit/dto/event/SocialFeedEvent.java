package com.hiit.dto.event;

import com.hiit.dto.response.SocialFeedResponse;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
@AllArgsConstructor
public class SocialFeedEvent {
    private String eventType;
    private Long workoutId;
    private SocialFeedResponse data;
    private LocalDateTime timestamp;
}
