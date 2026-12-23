package com.example.backend.dto;

import java.math.BigDecimal;

/** Số hóa đơn và tổng tiền các hóa đơn của một khách hàng. */
public record InvoiceSummary(long count, BigDecimal total) {
}
