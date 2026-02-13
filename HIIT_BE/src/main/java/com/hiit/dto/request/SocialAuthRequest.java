package com.hiit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class SocialAuthRequest {

    @NotBlank(message = "소셜 인증 토큰은 필수입니다")
    private String accessToken;

    private String nickname;  // 첫 가입 시 닉네임 (옵션)
}
