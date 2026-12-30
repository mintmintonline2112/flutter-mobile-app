package com.example.backend.dto;

import com.example.backend.entity.InvoiceStatus;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;

public record InvoiceResponse(
        Integer id, BigDecimal total, String payment, InvoiceStatus status, LocalDate created,
        LocalDate dueDate, Long daysLeft, List<InvoiceItemDto> items) {
}
