package com.hiit.dto.response;

import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FollowCountResponse {
    private Long followerCount;
    private Long followingCount;
}
