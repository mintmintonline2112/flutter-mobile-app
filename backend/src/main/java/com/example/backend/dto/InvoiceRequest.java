package com.example.backend.dto;

import com.example.backend.entity.InvoiceStatus;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.PositiveOrZero;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.LocalDate;

public record InvoiceRequest(
        @NotNull(message = "Tổng tiền không được để trống")
        @PositiveOrZero(message = "Tổng tiền không được âm")
        @Digits(integer = 13, fraction = 2, message = "Tổng tiền không hợp lệ")
        BigDecimal total,

        @NotBlank(message = "Hình thức thanh toán không được để trống")
        @Size(max = 50, message = "Hình thức thanh toán tối đa 50 ký tự")
        String payment,

        @NotNull(message = "Trạng thái không được để trống")
        InvoiceStatus status,

        @NotNull(message = "Ngày tạo không được để trống")
        LocalDate created) {
}
