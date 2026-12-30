package com.example.backend.dto;

import java.math.BigDecimal;

/** Một trang hóa đơn, kèm tổng tiền của mọi hóa đơn khớp bộ lọc (không chỉ trang này). */
public record InvoicePageResponse(PageResponse<InvoiceResponse> page, BigDecimal amount) {
}
