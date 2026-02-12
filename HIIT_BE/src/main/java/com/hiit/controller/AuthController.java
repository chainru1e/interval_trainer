package com.hiit.controller;

import com.hiit.dto.request.AuthRequest;
import com.hiit.dto.response.AuthResponse;
import com.hiit.service.AuthService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/auth")
@RequiredArgsConstructor
public class AuthController {

    private final AuthService authService;

    /**
     * Apple Sign In 로그인/회원가입
     * POST /api/auth/apple
     */
    @PostMapping("/apple")
    public ResponseEntity<AuthResponse> loginWithApple(@Valid @RequestBody AuthRequest request) {
        AuthResponse response = authService.loginWithApple(request);
        return ResponseEntity.ok(response);
    }

    /**
     * 토큰 갱신
     * POST /api/auth/refresh
     */
    @PostMapping("/refresh")
    public ResponseEntity<AuthResponse> refreshToken(@RequestHeader("Authorization") String bearerToken) {
        String refreshToken = bearerToken.replace("Bearer ", "");
        AuthResponse response = authService.refreshToken(refreshToken);
        return ResponseEntity.ok(response);
    }
}
