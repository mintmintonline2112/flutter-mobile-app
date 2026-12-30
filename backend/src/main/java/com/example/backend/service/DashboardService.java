package com.example.backend.service;

import static java.util.stream.Collectors.groupingBy;

import com.example.backend.common.util.StreamUtils;
import com.example.backend.dto.DashboardResponse;
import com.example.backend.dto.DashboardResponse.MonthStat;
import com.example.backend.dto.DashboardResponse.OverdueInvoice;
import com.example.backend.dto.DashboardResponse.OverdueStat;
import com.example.backend.dto.DashboardResponse.StatusStat;
import com.example.backend.dto.DashboardResponse.TopCustomer;
import com.example.backend.entity.Customer;
import com.example.backend.entity.Invoice;
import com.example.backend.entity.InvoiceStatus;
import com.example.backend.repository.CustomerRepository;
import com.example.backend.repository.InvoiceRepository;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.YearMonth;
import java.util.Arrays;
import java.util.Comparator;
import java.util.List;
import java.util.Map;
import java.util.stream.IntStream;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/** Thống kê bằng Stream: gom nhóm hóa đơn theo trạng thái, theo tháng và theo khách hàng. */
@Service
@Transactional(readOnly = true)
public class DashboardService {

    private static final int MONTHS = 6;
    private static final int TOP = 5;

    private final CustomerRepository customers;
    private final InvoiceRepository invoices;

    public DashboardService(CustomerRepository customers, InvoiceRepository invoices) {
        this.customers = customers;
        this.invoices = invoices;
    }

    public DashboardResponse get() {
        List<Invoice> all = invoices.findAllWithCustomer();
        Map<InvoiceStatus, List<Invoice>> byStatus = all.stream().collect(groupingBy(Invoice::getStatus));
        List<Invoice> paid = byStatus.getOrDefault(InvoiceStatus.Paid, List.of());

        return new DashboardResponse(
                customers.count(),
                all.size(),
                total(paid),
                total(byStatus.getOrDefault(InvoiceStatus.Sent, List.of())),
                statusStats(byStatus),
                monthStats(paid),
                topCustomers(all),
                overdue(all));
    }

    /** Luôn đủ các trạng thái, kể cả trạng thái chưa có hóa đơn nào. */
    private List<StatusStat> statusStats(Map<InvoiceStatus, List<Invoice>> byStatus) {
        return Arrays.stream(InvoiceStatus.values())
                .map(status -> {
                    List<Invoice> group = byStatus.getOrDefault(status, List.of());
                    return new StatusStat(status, group.size(), total(group));
                })
                .toList();
    }

    /** Doanh thu 6 tháng gần nhất, tháng không có doanh thu thì bằng 0. */
    private List<MonthStat> monthStats(List<Invoice> paid) {
        Map<YearMonth, List<Invoice>> byMonth = paid.stream()
                .collect(groupingBy(invoice -> YearMonth.from(invoice.getCreated())));
        YearMonth first = YearMonth.now().minusMonths(MONTHS - 1);
        return IntStream.range(0, MONTHS)
                .mapToObj(first::plusMonths)
                .map(month -> new MonthStat(month.toString(), total(byMonth.getOrDefault(month, List.of()))))
                .toList();
    }

    /** Khách hàng có tổng tiền cao nhất, không tính hóa đơn đã hủy. */
    private List<TopCustomer> topCustomers(List<Invoice> all) {
        return all.stream()
                .filter(invoice -> invoice.getStatus() != InvoiceStatus.Canceled)
                .collect(groupingBy(invoice -> invoice.getCustomer().getId()))
                .values().stream()
                .map(group -> {
                    Customer customer = group.getFirst().getCustomer();
                    return new TopCustomer(customer.getId(), customer.getName(), group.size(), total(group));
                })
                .sorted(Comparator.comparing(TopCustomer::total).reversed().thenComparing(TopCustomer::id))
                .limit(TOP)
                .toList();
    }

    private OverdueStat overdue(List<Invoice> all) {
        LocalDate today = LocalDate.now();
        List<Invoice> late = all.stream()
                .filter(invoice -> invoice.overdueDays(today) > 0)
                .sorted(Comparator.comparing(Invoice::getDueDate).thenComparing(Invoice::getId))
                .toList();
        List<OverdueInvoice> longest = late.stream()
                .limit(TOP)
                .map(invoice -> new OverdueInvoice(
                        invoice.getId(), invoice.getCustomer().getId(), invoice.getCustomer().getName(),
                        invoice.getTotal(), invoice.overdueDays(today)))
                .toList();
        return new OverdueStat(late.size(), total(late), longest);
    }

    private static BigDecimal total(List<Invoice> group) {
        return StreamUtils.sum(group, Invoice::getTotal);
    }
}
