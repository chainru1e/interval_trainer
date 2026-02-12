package com.hiit.service;

import com.hiit.dto.request.AuthRequest;
import com.hiit.dto.response.AuthResponse;
import com.hiit.entity.User;
import com.hiit.exception.EntityNotFoundException;
import com.hiit.exception.InvalidTokenException;
import com.hiit.repository.UserRepository;
import com.hiit.security.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final JwtTokenProvider jwtTokenProvider;

    /**
     * Apple Sign In 처리
     * - 기존 사용자면 로그인
     * - 신규 사용자면 회원가입 후 로그인
     */
    @Transactional
    public AuthResponse loginWithApple(AuthRequest request) {
        // TODO: Apple Identity Token 검증 로직 추가 필요
        // 실제 프로덕션에서는 Apple의 공개키로 토큰 검증해야 함
        String appleId = extractAppleIdFromToken(request.getIdentityToken());

        // 기존 사용자 확인
        User user = userRepository.findByAppleId(appleId)
                .orElseGet(() -> createNewUser(appleId, request.getNickname()));

        boolean isNewUser = user.getId() == null;

        // 신규 사용자면 저장
        if (isNewUser) {
            user = userRepository.save(user);
        }

        // JWT 토큰 생성
        String accessToken = jwtTokenProvider.createAccessToken(user.getId());
        String refreshToken = jwtTokenProvider.createRefreshToken(user.getId());

        return AuthResponse.builder()
                .accessToken(accessToken)
                .refreshToken(refreshToken)
                .expiresIn(jwtTokenProvider.getAccessTokenExpiration())
                .user(AuthResponse.UserResponse.builder()
                        .id(user.getId())
                        .nickname(user.getNickname())
                        .profileImageUrl(user.getProfileImageUrl())
                        .isNewUser(isNewUser)
                        .build())
                .build();
    }

    /**
     * Refresh Token으로 새로운 Access Token 발급
     */
    @Transactional(readOnly = true)
    public AuthResponse refreshToken(String refreshToken) {
        if (!jwtTokenProvider.validateToken(refreshToken)) {
            throw new InvalidTokenException("유효하지 않은 리프레시 토큰입니다");
        }

        String tokenType = jwtTokenProvider.getTokenType(refreshToken);
        if (!"refresh".equals(tokenType)) {
            throw new InvalidTokenException("토큰 타입이 올바르지 않습니다");
        }

        Long userId = jwtTokenProvider.getUserIdFromToken(refreshToken);
        User user = userRepository.findById(userId)
                .orElseThrow(() -> new EntityNotFoundException("User", userId));

        String newAccessToken = jwtTokenProvider.createAccessToken(userId);
        String newRefreshToken = jwtTokenProvider.createRefreshToken(userId);

        return AuthResponse.builder()
                .accessToken(newAccessToken)
                .refreshToken(newRefreshToken)
                .expiresIn(jwtTokenProvider.getAccessTokenExpiration())
                .user(AuthResponse.UserResponse.builder()
                        .id(user.getId())
                        .nickname(user.getNickname())
                        .profileImageUrl(user.getProfileImageUrl())
                        .isNewUser(false)
                        .build())
                .build();
    }

    // 신규 사용자 생성
    private User createNewUser(String appleId, String nickname) {
        return User.builder()
                .appleId(appleId)
                .nickname(nickname != null ? nickname : "러너" + System.currentTimeMillis() % 10000)
                .build();
    }

    // TODO: 실제 Apple Token 검증 로직 구현 필요
    private String extractAppleIdFromToken(String identityToken) {
        // 개발 단계에서는 토큰을 그대로 appleId로 사용
        // 실제로는 JWT 디코딩 후 sub(subject) 클레임 추출 필요
        return identityToken;
    }
}
