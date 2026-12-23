package com.example.backend.dto;

import com.example.backend.entity.InvoiceStatus;
import java.math.BigDecimal;

/** Điều kiện tìm hóa đơn, lấy từ ?status=&payment=&total=. Điều kiện nào null thì bỏ qua. */
public record InvoiceFilter(InvoiceStatus status, String payment, BigDecimal total) {
}
