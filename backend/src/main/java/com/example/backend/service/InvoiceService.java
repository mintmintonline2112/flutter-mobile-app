package com.example.backend.service;

import static com.example.backend.common.util.StreamUtils.optionalFilter;

import com.example.backend.common.exception.NotFoundException;
import com.example.backend.common.util.StreamUtils;
import com.example.backend.common.util.TextUtils;
import com.example.backend.dto.InvoiceFilter;
import com.example.backend.dto.InvoiceRequest;
import com.example.backend.dto.InvoiceResponse;
import com.example.backend.dto.InvoiceSummary;
import com.example.backend.entity.Invoice;
import com.example.backend.mapper.InvoiceMapper;
import com.example.backend.repository.InvoiceRepository;
import java.util.List;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class InvoiceService {

    private static final String LABEL = "hóa đơn";

    private final InvoiceRepository invoices;
    private final CustomerService customers;

    public InvoiceService(InvoiceRepository invoices, CustomerService customers) {
        this.invoices = invoices;
        this.customers = customers;
    }

    /** Tìm hóa đơn theo status, payment hoặc total; kết quả mới nhất trước. */
    public List<InvoiceResponse> search(Integer customerId, InvoiceFilter filter) {
        return findAll(customerId).stream()
                .filter(optionalFilter(filter.status(), status -> i -> i.getStatus() == status))
                .filter(optionalFilter(TextUtils.trimToNull(filter.payment()),
                        payment -> i -> TextUtils.containsIgnoreAccent(i.getPayment(), payment)))
                // compareTo để 100 và 100.00 được coi là bằng nhau
                .filter(optionalFilter(filter.total(), total -> i -> i.getTotal().compareTo(total) == 0))
                .map(InvoiceMapper::toResponse)
                .toList();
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
        return InvoiceMapper.toResponse(invoices.save(InvoiceMapper.apply(request, invoice)));
    }
}
