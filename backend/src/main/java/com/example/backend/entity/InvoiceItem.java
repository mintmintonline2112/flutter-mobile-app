package com.example.backend.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Embeddable;
import java.math.BigDecimal;

/** Một dòng sản phẩm trong hóa đơn. */
@Embeddable
public record InvoiceItem(
        @Column(nullable = false, length = 150) String name,
        @Column(nullable = false) Integer quantity,
        @Column(name = "unit_price", nullable = false, precision = 15, scale = 2) BigDecimal unitPrice) {

    public BigDecimal lineTotal() {
        return unitPrice.multiply(BigDecimal.valueOf(quantity));
    }
}
