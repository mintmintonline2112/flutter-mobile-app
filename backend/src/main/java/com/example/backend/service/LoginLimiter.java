package com.example.backend.service;

import com.example.backend.common.exception.ApiException;
import java.time.Duration;
import java.time.Instant;
import java.util.Locale;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Component;

/** Chống dò mật khẩu: sai 5 lần liên tiếp thì phải chờ 1 phút. */
@Component
public class LoginLimiter {

    private static final int MAX_FAILURES = 5;
    private static final Duration WAIT = Duration.ofMinutes(1);

    private record Failures(int count, Instant last) {
        boolean expired() {
            return last.plus(WAIT).isBefore(Instant.now());
        }
    }

    private final Map<String, Failures> failures = new ConcurrentHashMap<>();

    public void check(String username) {
        Failures current = failures.get(key(username));
        if (current != null && current.count() >= MAX_FAILURES && !current.expired()) {
            throw new ApiException(HttpStatus.TOO_MANY_REQUESTS, "Sai quá nhiều lần, hãy thử lại sau 1 phút");
        }
    }

    public void failed(String username) {
        failures.values().removeIf(Failures::expired); // tránh phình bộ nhớ
        failures.merge(key(username), new Failures(1, Instant.now()),
                (old, one) -> new Failures(old.count() + 1, one.last()));
    }

    public void succeeded(String username) {
        failures.remove(key(username));
    }

    private static String key(String username) {
        return username.toLowerCase(Locale.ROOT);
    }
}
