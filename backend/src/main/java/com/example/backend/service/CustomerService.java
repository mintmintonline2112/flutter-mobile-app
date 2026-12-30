package com.example.backend.service;

import com.example.backend.common.util.TextUtils;
import com.example.backend.dto.CustomerRequest;
import com.example.backend.dto.CustomerResponse;
import com.example.backend.dto.PageResponse;
import com.example.backend.entity.Customer;
import com.example.backend.mapper.CustomerMapper;
import com.example.backend.repository.CustomerRepository;
import com.example.backend.repository.InvoiceRepository;
import java.util.List;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
@Transactional(readOnly = true)
public class CustomerService {

    private static final String LABEL = "khách hàng";

    private final CustomerRepository customers;
    private final InvoiceRepository invoices;

    public CustomerService(CustomerRepository customers, InvoiceRepository invoices) {
        this.customers = customers;
        this.invoices = invoices;
    }

    /** Tìm theo tên, không phân biệt hoa thường và dấu; MySQL không coi "đ" là "d" nên lọc bằng Java. */
    public PageResponse<CustomerResponse> search(String name, int page, int size) {
        String keyword = name.strip();
        if (keyword.isEmpty()) {
            return findPage(page, PageResponse.limitSize(size));
        }
        List<Customer> found = customers.findAllByOrderByIdDesc().stream()
                .filter(customer -> TextUtils.containsIgnoreAccent(customer.getName(), keyword))
                .toList();
        return PageResponse.slice(found, page, size, CustomerMapper::toResponse);
    }

    /** Không tìm gì thì để database cắt trang, không phải tải hết khách hàng. */
    private PageResponse<CustomerResponse> findPage(int page, int size) {
        long total = customers.count();
        int current = PageResponse.limitPage(page, size, total);
        List<CustomerResponse> items = customers
                .findAll(PageRequest.of(current, size, Sort.by("id").descending()))
                .map(CustomerMapper::toResponse)
                .getContent();
        return new PageResponse<>(items, current, size, total);
    }

    public CustomerResponse get(Integer id) {
        return CustomerMapper.toResponse(find(id));
    }

    @Transactional
    public CustomerResponse create(CustomerRequest request) {
        return save(request, new Customer());
    }

    @Transactional
    public CustomerResponse update(Integer id, CustomerRequest request) {
        return save(request, find(id));
    }

    /** Xóa khách hàng cùng toàn bộ hóa đơn của khách hàng đó. */
    @Transactional
    public void delete(Integer id) {
        Customer customer = find(id);
        invoices.deleteAllOfCustomer(id);
        customers.delete(customer);
    }

    /** Lấy entity để service khác dùng lại; không có thì báo 404. */
    Customer find(Integer id) {
        return customers.getOrThrow(id, LABEL);
    }

    private CustomerResponse save(CustomerRequest request, Customer customer) {
        return CustomerMapper.toResponse(customers.save(CustomerMapper.apply(request, customer)));
    }
}
