package com.example.backend.entity;

import jakarta.persistence.CollectionTable;
import jakarta.persistence.Column;
import jakarta.persistence.ElementCollection;
import jakarta.persistence.Entity;
import jakarta.persistence.EnumType;
import jakarta.persistence.Enumerated;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.OrderColumn;
import jakarta.persistence.PrimaryKeyJoinColumn;
import jakarta.persistence.SecondaryTable;
import jakarta.persistence.Table;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.List;
import org.hibernate.annotations.BatchSize;

@Entity
@Table(name = "invoice")
@SecondaryTable(name = "invoice_due", pkJoinColumns = @PrimaryKeyJoinColumn(name = "invoice_id"))
public class Invoice {

    /** Hạn mặc định khi hóa đơn không chọn hạn riêng, tính từ ngày tạo. */
    private static final int PAYMENT_DAYS = 7;

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Integer id;

    @Column(nullable = false, precision = 15, scale = 2)
    private BigDecimal total;

    @Column(nullable = false, length = 50)
    private String payment;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false)
    private InvoiceStatus status;

    @Column(nullable = false)
    private LocalDate created;

    /** Nằm ở bảng riêng để giữ nguyên bảng invoice của đề; null là dùng hạn mặc định. */
    @Column(name = "due_date", table = "invoice_due")
    private LocalDate dueDate;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;

    @ElementCollection
    @CollectionTable(name = "invoice_item", joinColumns = @JoinColumn(name = "invoice_id"))
    @OrderColumn(name = "line_no")
    @BatchSize(size = 100) // lấy sản phẩm của cả trang hóa đơn trong một câu truy vấn
    private List<InvoiceItem> items = new ArrayList<>();

    public LocalDate getDueDate() {
        return dueDate != null ? dueDate : created.plusDays(PAYMENT_DAYS);
    }

    public void setDueDate(LocalDate dueDate) {
        this.dueDate = dueDate;
    }

    /** Số ngày còn lại tới hạn, số âm là đã trễ; null nếu không phải chờ thu tiền. */
    public Long daysLeft(LocalDate today) {
        return status == InvoiceStatus.Sent ? ChronoUnit.DAYS.between(today, getDueDate()) : null;
    }

    /** Số ngày quá hạn thanh toán; 0 nếu chưa quá hạn hoặc không phải chờ thu tiền. */
    public long overdueDays(LocalDate today) {
        Long daysLeft = daysLeft(today);
        return daysLeft == null ? 0 : Math.max(0, -daysLeft);
    }

    public List<InvoiceItem> getItems() {
        return items;
    }

    public void setItems(List<InvoiceItem> items) {
        this.items.clear();
        this.items.addAll(items);
    }

    public Integer getId() {
        return id;
    }

    public BigDecimal getTotal() {
        return total;
    }

    public void setTotal(BigDecimal total) {
        this.total = total;
    }

    public String getPayment() {
        return payment;
    }

    public void setPayment(String payment) {
        this.payment = payment;
    }

    public InvoiceStatus getStatus() {
        return status;
    }

    public void setStatus(InvoiceStatus status) {
        this.status = status;
    }

    public LocalDate getCreated() {
        return created;
    }

    public void setCreated(LocalDate created) {
        this.created = created;
    }

    public Customer getCustomer() {
        return customer;
    }

    public void setCustomer(Customer customer) {
        this.customer = customer;
    }
}
