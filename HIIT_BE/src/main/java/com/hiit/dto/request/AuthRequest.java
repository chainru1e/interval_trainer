package com.hiit.dto.request;

import jakarta.validation.constraints.NotBlank;
import lombok.*;

@Getter @Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class AuthRequest {

    @NotBlank(message = "Apple ID 토큰은 필수입니다")
    private String identityToken;  // Apple Sign In에서 받은 토큰

    private String nickname;       // 첫 가입 시 닉네임 (옵션)
}
