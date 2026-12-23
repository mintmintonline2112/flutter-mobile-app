package com.example.backend.mapper;

import com.example.backend.common.util.TextUtils;
import com.example.backend.dto.CustomerRequest;
import com.example.backend.dto.CustomerResponse;
import com.example.backend.entity.Customer;

public final class CustomerMapper {

    private CustomerMapper() {
    }

    public static CustomerResponse toResponse(Customer customer) {
        return new CustomerResponse(
                customer.getId(), customer.getName(), customer.getAddress(), customer.getPhone());
    }

    public static Customer apply(CustomerRequest request, Customer customer) {
        customer.setName(request.name().strip());
        customer.setAddress(TextUtils.trimToNull(request.address()));
        customer.setPhone(TextUtils.trimToNull(request.phone()));
        return customer;
    }
}
