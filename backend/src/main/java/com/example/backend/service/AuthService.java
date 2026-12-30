package com.example.backend.service;

import com.example.backend.common.exception.ApiException;
import com.example.backend.dto.AuthRequest;
import com.example.backend.dto.AuthResponse;
import com.example.backend.dto.AuthStatus;
import com.example.backend.entity.AppUser;
import com.example.backend.entity.AuthToken;
import com.example.backend.repository.AppUserRepository;
import com.example.backend.repository.AuthTokenRepository;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.Base64;
import java.util.HexFormat;
import java.util.Optional;
import org.springframework.http.HttpStatus;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class AuthService {

    private static final int TOKEN_DAYS = 30;
    private static final int MIN_PASSWORD = 8;
    private static final int MAX_PASSWORD_BYTES = 72; // giới hạn của bcrypt

    private final AppUserRepository users;
    private final AuthTokenRepository tokens;
    private final PasswordEncoder encoder;
    private final LoginLimiter limiter;
    private final SecureRandom random = new SecureRandom();
    private final String dummyHash;

    public AuthService(AppUserRepository users, AuthTokenRepository tokens, PasswordEncoder encoder,
                       LoginLimiter limiter) {
        this.users = users;
        this.tokens = tokens;
        this.encoder = encoder;
        this.limiter = limiter;
        this.dummyHash = encoder.encode("dummy");
    }

    public AuthStatus status() {
        return new AuthStatus(users.count() == 0);
    }

    /** Tạo tài khoản đầu tiên; đã có tài khoản thì từ chối. */
    @Transactional
    public AuthResponse setup(AuthRequest request) {
        if (users.count() > 0) {
            throw new ApiException(HttpStatus.CONFLICT, "Đã có tài khoản, hãy đăng nhập");
        }
        String password = request.password();
        if (password.length() < MIN_PASSWORD) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Mật khẩu phải có ít nhất 8 ký tự");
        }
        if (password.getBytes(StandardCharsets.UTF_8).length > MAX_PASSWORD_BYTES) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Mật khẩu quá dài");
        }
        return issueToken(users.save(new AppUser(request.username().strip(), encoder.encode(password))));
    }

    @Transactional
    public AuthResponse login(AuthRequest request) {
        String username = request.username().strip();
        limiter.check(username);
        Optional<AppUser> user = users.findByUsername(username);
        // Vẫn so mật khẩu khi không có tài khoản, để thời gian trả lời không lộ tên nào tồn tại
        boolean matches = encoder.matches(request.password(), user.map(AppUser::getPasswordHash).orElse(dummyHash));
        if (user.isEmpty() || !matches) {
            limiter.failed(username);
            throw new ApiException(HttpStatus.UNAUTHORIZED, "Sai tên đăng nhập hoặc mật khẩu");
        }
        limiter.succeeded(username);
        return issueToken(user.get());
    }

    @Transactional
    public void logout(String token) {
        tokens.deleteById(hash(token));
    }

    /** Tên đăng nhập của token, rỗng nếu token sai hoặc hết hạn. */
    public Optional<String> authenticate(String token) {
        return tokens.findUsername(hash(token), LocalDateTime.now());
    }

    private AuthResponse issueToken(AppUser user) {
        LocalDateTime now = LocalDateTime.now();
        tokens.deleteExpired(now);
        byte[] bytes = new byte[32];
        random.nextBytes(bytes);
        String token = Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
        tokens.save(new AuthToken(hash(token), user, now.plusDays(TOKEN_DAYS)));
        return new AuthResponse(token, user.getUsername());
    }

    private static String hash(String token) {
        try {
            byte[] digest = MessageDigest.getInstance("SHA-256").digest(token.getBytes(StandardCharsets.UTF_8));
            return HexFormat.of().formatHex(digest);
        } catch (NoSuchAlgorithmException e) {
            throw new IllegalStateException(e);
        }
    }
}
