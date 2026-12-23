package com.example.backend.repository;

import com.example.backend.common.repository.BaseRepository;
import com.example.backend.entity.Customer;
import java.util.List;

public interface CustomerRepository extends BaseRepository<Customer> {

    List<Customer> findByNameContainingIgnoreCaseOrderByIdDesc(String name);
}
