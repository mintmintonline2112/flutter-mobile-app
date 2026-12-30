package com.example.backend.mapper;

import com.example.backend.common.util.StreamUtils;
import com.example.backend.dto.InvoiceItemDto;
import com.example.backend.dto.InvoiceRequest;
import com.example.backend.dto.InvoiceResponse;
import com.example.backend.entity.Invoice;
import com.example.backend.entity.InvoiceItem;
import java.time.LocalDate;

public final class InvoiceMapper {

    private InvoiceMapper() {
    }

    public static InvoiceResponse toResponse(Invoice invoice) {
        return new InvoiceResponse(
                invoice.getId(), invoice.getTotal(), invoice.getPayment(),
                invoice.getStatus(), invoice.getCreated(),
                invoice.getDueDate(), invoice.daysLeft(LocalDate.now()),
                invoice.getItems().stream()
                        .map(item -> new InvoiceItemDto(item.name(), item.quantity(), item.unitPrice()))
                        .toList());
    }

    public static Invoice apply(InvoiceRequest request, Invoice invoice) {
        if (request.items() != null) {
            invoice.setItems(request.items().stream()
                    .map(item -> new InvoiceItem(item.name().strip(), item.quantity(), item.unitPrice()))
                    .toList());
        }
        invoice.setTotal(invoice.getItems().isEmpty()
                ? request.total()
                : StreamUtils.sum(invoice.getItems(), InvoiceItem::lineTotal));
        invoice.setPayment(request.payment().strip());
        invoice.setStatus(request.status());
        invoice.setCreated(request.created());
        if (request.dueDate() != null) {
            invoice.setDueDate(request.dueDate());
        }
        return invoice;
    }
}
