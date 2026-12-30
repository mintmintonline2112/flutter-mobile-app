package com.example.backend.dto;

/** needsSetup = true khi chưa có tài khoản nào, app sẽ hiện form tạo tài khoản đầu tiên. */
public record AuthStatus(boolean needsSetup) {
}
