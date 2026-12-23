package com.example.backend.common.exception;

public class NotFoundException extends RuntimeException {

    public NotFoundException(String message) {
        super(message);
    }

    public static NotFoundException of(String label, Integer id) {
        return new NotFoundException("Không tìm thấy %s %d".formatted(label, id));
    }
}
