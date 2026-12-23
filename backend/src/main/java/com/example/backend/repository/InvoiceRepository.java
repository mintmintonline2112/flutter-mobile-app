package com.example.backend.repository;

import com.example.backend.common.repository.BaseRepository;
import com.example.backend.entity.Invoice;
import java.util.List;
import java.util.Optional;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;

public interface InvoiceRepository extends BaseRepository<Invoice> {

    /** Hóa đơn của một khách hàng, mới nhất trước. */
    List<Invoice> findByCustomerIdOrderByCreatedDescIdDesc(Integer customerId);

    Optional<Invoice> findByIdAndCustomerId(Integer id, Integer customerId);

    /** Lấy kèm khách hàng trong một câu truy vấn, tránh truy vấn lại từng khách hàng. */
    @Query("select i from Invoice i join fetch i.customer")
    List<Invoice> findAllWithCustomer();

    @Modifying
    @Query("delete from Invoice i where i.customer.id = :customerId")
    void deleteAllOfCustomer(Integer customerId);
}
