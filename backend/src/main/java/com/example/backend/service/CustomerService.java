package com.example.backend.service;

import com.example.backend.common.util.StreamUtils;
import com.example.backend.dto.CustomerRequest;
import com.example.backend.dto.CustomerResponse;
import com.example.backend.entity.Customer;
import com.example.backend.mapper.CustomerMapper;
import com.example.backend.repository.CustomerRepository;
import com.example.backend.repository.InvoiceRepository;
import java.util.List;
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

    public List<CustomerResponse> search(String name) {
        return StreamUtils.mapToList(
                customers.findByNameContainingIgnoreCaseOrderByIdDesc(name.strip()),
                CustomerMapper::toResponse);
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
