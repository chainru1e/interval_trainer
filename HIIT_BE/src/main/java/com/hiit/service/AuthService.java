package com.hiit.service;

import com.hiit.dto.request.AuthRequest;
import com.hiit.dto.request.SocialAuthRequest;
import com.hiit.dto.response.AuthResponse;
import com.hiit.entity.User;
import com.hiit.exception.EntityNotFoundException;
import com.hiit.exception.InvalidTokenException;
import com.hiit.repository.UserRepository;
import com.hiit.security.JwtTokenProvider;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.client.RestTemplate;
import org.springframework.http.*;

import java.util.Map;

@Slf4j
@Service
@RequiredArgsConstructor
public class AuthService {

    private final UserRepository userRepository;
    private final JwtTokenProvider jwtTokenProvider;
    private final RestTemplate restTemplate = new RestTemplate();

    // ========== Apple Sign In ==========

    @Transactional
    public AuthResponse loginWithApple(AuthRequest request) {
        String appleId = extractAppleIdFromToken(request.getIdentityToken());

        // 레거시 호환: appleId로 먼저 찾고, 없으면 provider 방식으로 찾기
        User user = userRepository.findByAppleId(appleId)
                .or(() -> userRepository.findByAuthProviderAndProviderId("APPLE", appleId))
                .orElse(null);

        boolean isNewUser = (user == null);

        if (isNewUser) {
            user = User.builder()
                    .authProvider("APPLE")
                    .providerId(appleId)
                    .appleId(appleId)
                    .nickname(request.getNickname() != null ? request.getNickname() : generateNickname())
                    .build();
            user = userRepository.save(user);
        }

        return buildAuthResponse(user, isNewUser);
    }

    // ========== 네이버 로그인 ==========

    @Transactional
    public AuthResponse loginWithNaver(SocialAuthRequest request) {
        // 네이버 프로필 API 호출
        Map<String, Object> profile = fetchNaverProfile(request.getAccessToken());

        @SuppressWarnings("unchecked")
        Map<String, Object> response = (Map<String, Object>) profile.get("response");
        String naverId = (String) response.get("id");
        String nickname = (String) response.get("nickname");
        String email = (String) response.get("email");
        String profileImage = (String) response.get("profile_image");

        return findOrCreateSocialUser("NAVER", naverId, nickname, email, profileImage);
    }

    // ========== 카카오 로그인 ==========

    @Transactional
    public AuthResponse loginWithKakao(SocialAuthRequest request) {
        // 카카오 사용자 정보 API 호출
        Map<String, Object> profile = fetchKakaoProfile(request.getAccessToken());

        String kakaoId = String.valueOf(profile.get("id"));

        @SuppressWarnings("unchecked")
        Map<String, Object> kakaoAccount = (Map<String, Object>) profile.get("kakao_account");
        @SuppressWarnings("unchecked")
        Map<String, Object> kakaoProfile = kakaoAccount != null
                ? (Map<String, Object>) kakaoAccount.get("profile") : null;

        String nickname = kakaoProfile != null ? (String) kakaoProfile.get("nickname") : null;
        String email = kakaoAccount != null ? (String) kakaoAccount.get("email") : null;
        String profileImage = kakaoProfile != null ? (String) kakaoProfile.get("profile_image_url") : null;

        return findOrCreateSocialUser("KAKAO", kakaoId, nickname, email, profileImage);
    }

    // ========== 구글 로그인 ==========

    @Transactional
    public AuthResponse loginWithGoogle(SocialAuthRequest request) {
        // 구글 토큰 정보 API 호출
        Map<String, Object> profile = fetchGoogleProfile(request.getAccessToken());

        String googleId = (String) profile.get("sub");
        String nickname = (String) profile.get("name");
        String email = (String) profile.get("email");
        String profileImage = (String) profile.get("picture");

        return findOrCreateSocialUser("GOOGLE", googleId, nickname, email, profileImage);
    }

    // ========== Refresh Token ==========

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

        return buildAuthResponse(user, false);
    }

    // ========== 공통 헬퍼 메서드 ==========

    private AuthResponse findOrCreateSocialUser(String provider, String providerId,
                                                 String nickname, String email, String profileImage) {
        User user = userRepository.findByAuthProviderAndProviderId(provider, providerId)
                .orElse(null);

        boolean isNewUser = (user == null);

        if (isNewUser) {
            user = User.builder()
                    .authProvider(provider)
                    .providerId(providerId)
                    .nickname(nickname != null ? nickname : generateNickname())
                    .email(email)
                    .profileImageUrl(profileImage)
                    .build();
            user = userRepository.save(user);
        } else {
            // 기존 유저: 프로필 이미지 업데이트
            if (profileImage != null) {
                user.setProfileImageUrl(profileImage);
            }
        }

        return buildAuthResponse(user, isNewUser);
    }

    private AuthResponse buildAuthResponse(User user, boolean isNewUser) {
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

    private String generateNickname() {
        return "러너" + System.currentTimeMillis() % 10000;
    }

    // ========== 외부 API 호출 ==========

    @SuppressWarnings("unchecked")
    private Map<String, Object> fetchNaverProfile(String accessToken) {
        HttpHeaders headers = new HttpHeaders();
        headers.setBearerAuth(accessToken);
        HttpEntity<Void> entity = new HttpEntity<>(headers);

        ResponseEntity<Map> response = restTemplate.exchange(
                "https://openapi.naver.com/v1/nid/me",
                HttpMethod.GET, entity, Map.class);

        return response.getBody();
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> fetchKakaoProfile(String accessToken) {
        HttpHeaders headers = new HttpHeaders();
        headers.setBearerAuth(accessToken);
        HttpEntity<Void> entity = new HttpEntity<>(headers);

        ResponseEntity<Map> response = restTemplate.exchange(
                "https://kapi.kakao.com/v2/user/me",
                HttpMethod.GET, entity, Map.class);

        return response.getBody();
    }

    @SuppressWarnings("unchecked")
    private Map<String, Object> fetchGoogleProfile(String accessToken) {
        HttpHeaders headers = new HttpHeaders();
        headers.setBearerAuth(accessToken);
        HttpEntity<Void> entity = new HttpEntity<>(headers);

        ResponseEntity<Map> response = restTemplate.exchange(
                "https://www.googleapis.com/oauth2/v3/userinfo",
                HttpMethod.GET, entity, Map.class);

        return response.getBody();
    }

    // TODO: 실제 Apple Token 검증 로직 구현 필요
    private String extractAppleIdFromToken(String identityToken) {
        return identityToken;
    }
}
