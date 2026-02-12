package com.hiit.dto.response;

import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AuthResponse {

    private String accessToken;
    private String refreshToken;
    private Long expiresIn;         // 액세스 토큰 만료 시간 (초)
    private UserResponse user;

    @Getter @Setter
    @NoArgsConstructor
    @AllArgsConstructor
    @Builder
    public static class UserResponse {
        private Long id;
        private String nickname;
        private String profileImageUrl;
        private Boolean isNewUser;  // 신규 가입 여부
    }
}
