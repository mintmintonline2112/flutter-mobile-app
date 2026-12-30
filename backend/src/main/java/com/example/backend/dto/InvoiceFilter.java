package com.example.backend.dto;

import com.example.backend.entity.InvoiceStatus;
import java.math.BigDecimal;
import java.time.LocalDate;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.format.annotation.DateTimeFormat.ISO;

/**
 * Điều kiện tìm hóa đơn, lấy từ ?status=&payment=&total=&from=&to=&overdue=. Điều kiện nào null thì bỏ qua.
 * from và to là ngày tạo dạng yyyy-MM-dd, tính cả hai đầu; overdue=true chỉ lấy hóa đơn quá hạn.
 */
public record InvoiceFilter(
        InvoiceStatus status,
        String payment,
        BigDecimal total,
        @DateTimeFormat(iso = ISO.DATE) LocalDate from,
        @DateTimeFormat(iso = ISO.DATE) LocalDate to,
        Boolean overdue) {
}
