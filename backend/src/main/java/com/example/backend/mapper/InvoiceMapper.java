package com.example.backend.mapper;

import com.example.backend.dto.InvoiceRequest;
import com.example.backend.dto.InvoiceResponse;
import com.example.backend.entity.Invoice;

public final class InvoiceMapper {

    private InvoiceMapper() {
    }

    public static InvoiceResponse toResponse(Invoice invoice) {
        return new InvoiceResponse(
                invoice.getId(), invoice.getTotal(), invoice.getPayment(),
                invoice.getStatus(), invoice.getCreated());
    }

    public static Invoice apply(InvoiceRequest request, Invoice invoice) {
        invoice.setTotal(request.total());
        invoice.setPayment(request.payment().strip());
        invoice.setStatus(request.status());
        invoice.setCreated(request.created());
        return invoice;
    }
}
