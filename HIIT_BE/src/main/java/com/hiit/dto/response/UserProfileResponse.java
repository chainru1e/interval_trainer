package com.hiit.dto.response;

import com.hiit.entity.User;
import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UserProfileResponse {

    private Long id;
    private String nickname;
    private String profileImageUrl;
    private String email;
    private String authProvider;
    private Boolean isWorkoutVisible;

    public static UserProfileResponse from(User user) {
        return UserProfileResponse.builder()
                .id(user.getId())
                .nickname(user.getNickname())
                .profileImageUrl(user.getProfileImageUrl())
                .email(user.getEmail())
                .authProvider(user.getAuthProvider())
                .isWorkoutVisible(user.getIsWorkoutVisible())
                .build();
    }
}
