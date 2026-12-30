package com.example.backend.dto;

import com.example.backend.entity.InvoiceStatus;
import java.math.BigDecimal;
import java.util.List;

/** Số liệu cho trang Tổng quan. */
public record DashboardResponse(
        long customerCount,
        long invoiceCount,
        BigDecimal revenue,
        BigDecimal pending,
        List<StatusStat> byStatus,
        List<MonthStat> byMonth,
        List<TopCustomer> topCustomers,
        OverdueStat overdue) {

    /** Hóa đơn quá hạn: tổng số, tổng tiền và vài hóa đơn trễ lâu nhất. */
    public record OverdueStat(long count, BigDecimal total, List<OverdueInvoice> longest) {
    }

    public record OverdueInvoice(
            Integer id, Integer customerId, String customerName, BigDecimal total, long days) {
    }

    public record StatusStat(InvoiceStatus status, long count, BigDecimal total) {
    }

    /** Doanh thu (hóa đơn Paid) trong một tháng, month dạng yyyy-MM. */
    public record MonthStat(String month, BigDecimal revenue) {
    }

    public record TopCustomer(Integer id, String name, long invoiceCount, BigDecimal total) {
    }
}
