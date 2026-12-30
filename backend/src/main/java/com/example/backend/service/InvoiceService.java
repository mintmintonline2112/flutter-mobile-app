package com.example.backend.service;

import static com.example.backend.common.util.StreamUtils.optionalFilter;

import com.example.backend.common.exception.ApiException;
import com.example.backend.common.exception.NotFoundException;
import com.example.backend.common.util.StreamUtils;
import com.example.backend.common.util.TextUtils;
import com.example.backend.dto.InvoiceFilter;
import com.example.backend.dto.InvoicePageResponse;
import com.example.backend.dto.InvoiceRequest;
import com.example.backend.dto.InvoiceResponse;
import com.example.backend.dto.InvoiceSummary;
import com.example.backend.dto.PageResponse;
import com.example.backend.entity.Invoice;
import com.example.backend.mapper.InvoiceMapper;
import com.example.backend.repository.InvoiceRepository;
import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class InvoiceService {

    private static final String LABEL = "hóa đơn";
    private static final BigDecimal MAX_TOTAL = BigDecimal.TEN.pow(13); // cột total là DECIMAL(15, 2)

    private final InvoiceRepository invoices;
    private final CustomerService customers;

    public InvoiceService(InvoiceRepository invoices, CustomerService customers) {
        this.invoices = invoices;
        this.customers = customers;
    }

    /** Tìm hóa đơn theo status, payment, total và khoảng ngày tạo; kết quả mới nhất trước. */
    public InvoicePageResponse search(Integer customerId, InvoiceFilter filter, int page, int size) {
        LocalDate today = LocalDate.now();
        List<Invoice> found = findAll(customerId).stream()
                .filter(optionalFilter(filter.status(), status -> i -> i.getStatus() == status))
                .filter(optionalFilter(TextUtils.trimToNull(filter.payment()),
                        payment -> i -> TextUtils.containsIgnoreAccent(i.getPayment(), payment)))
                // compareTo để 100 và 100.00 được coi là bằng nhau
                .filter(optionalFilter(filter.total(), total -> i -> i.getTotal().compareTo(total) == 0))
                .filter(optionalFilter(filter.from(), from -> i -> !i.getCreated().isBefore(from)))
                .filter(optionalFilter(filter.to(), to -> i -> !i.getCreated().isAfter(to)))
                .filter(optionalFilter(filter.overdue(), overdue -> i -> (i.overdueDays(today) > 0) == overdue))
                .toList();
        return new InvoicePageResponse(
                PageResponse.slice(found, page, size, InvoiceMapper::toResponse),
                StreamUtils.sum(found, Invoice::getTotal));
    }

    /** Đếm số hóa đơn và tính tổng tiền. */
    public InvoiceSummary summarize(Integer customerId) {
        List<Invoice> all = findAll(customerId);
        return new InvoiceSummary(all.size(), StreamUtils.sum(all, Invoice::getTotal));
    }

    @Transactional
    public InvoiceResponse create(Integer customerId, InvoiceRequest request) {
        Invoice invoice = new Invoice();
        invoice.setCustomer(customers.find(customerId));
        return save(request, invoice);
    }

    @Transactional
    public InvoiceResponse update(Integer customerId, Integer id, InvoiceRequest request) {
        return save(request, find(customerId, id));
    }

    @Transactional
    public void delete(Integer customerId, Integer id) {
        invoices.delete(find(customerId, id));
    }

    private List<Invoice> findAll(Integer customerId) {
        customers.find(customerId); // báo 404 nếu khách hàng không tồn tại
        return invoices.findByCustomerIdOrderByCreatedDescIdDesc(customerId);
    }

    private Invoice find(Integer customerId, Integer id) {
        return invoices.findByIdAndCustomerId(id, customerId)
                .orElseThrow(() -> NotFoundException.of(LABEL, id));
    }

    private InvoiceResponse save(InvoiceRequest request, Invoice invoice) {
        if (request.itemsTotal().compareTo(MAX_TOTAL) >= 0) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Tổng tiền quá lớn");
        }
        LocalDate created = request.created();
        // Hóa đơn cũ lỡ có ngày tương lai vẫn sửa được phần khác
        if (created.isAfter(LocalDate.now()) && !created.equals(invoice.getCreated())) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Ngày tạo không được ở tương lai");
        }
        if (request.dueDate() != null && request.dueDate().isBefore(created)) {
            throw new ApiException(HttpStatus.BAD_REQUEST, "Hạn thanh toán không được trước ngày tạo");
        }
        return InvoiceMapper.toResponse(invoices.save(InvoiceMapper.apply(request, invoice)));
    }
}
