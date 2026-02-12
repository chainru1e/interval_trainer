package com.hiit.dto.response;

import com.hiit.entity.Follow;
import com.hiit.entity.User;
import lombok.*;

import java.time.LocalDateTime;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class FollowResponse {
    private Long userId;
    private String nickname;
    private String profileImageUrl;
    private LocalDateTime followedAt;

    public static FollowResponse fromFollower(Follow follow) {
        User follower = follow.getFollower();
        return FollowResponse.builder()
                .userId(follower.getId())
                .nickname(follower.getNickname())
                .profileImageUrl(follower.getProfileImageUrl())
                .followedAt(follow.getCreatedAt())
                .build();
    }

    public static FollowResponse fromFollowing(Follow follow) {
        User following = follow.getFollowing();
        return FollowResponse.builder()
                .userId(following.getId())
                .nickname(following.getNickname())
                .profileImageUrl(following.getProfileImageUrl())
                .followedAt(follow.getCreatedAt())
                .build();
    }
}
