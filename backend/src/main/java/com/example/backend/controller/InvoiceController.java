package com.example.backend.controller;

import com.example.backend.dto.InvoiceFilter;
import com.example.backend.dto.InvoicePageResponse;
import com.example.backend.dto.InvoiceRequest;
import com.example.backend.dto.InvoiceResponse;
import com.example.backend.dto.InvoiceSummary;
import com.example.backend.service.InvoiceService;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/customers/{customerId}/invoices")
public class InvoiceController {

    private final InvoiceService service;

    public InvoiceController(InvoiceService service) {
        this.service = service;
    }

    @GetMapping
    public InvoicePageResponse search(@PathVariable Integer customerId, InvoiceFilter filter,
                                      @RequestParam(defaultValue = "0") int page,
                                      @RequestParam(defaultValue = "20") int size) {
        return service.search(customerId, filter, page, size);
    }

    @GetMapping("/summary")
    public InvoiceSummary summary(@PathVariable Integer customerId) {
        return service.summarize(customerId);
    }

    @PostMapping
    @ResponseStatus(HttpStatus.CREATED)
    public InvoiceResponse create(@PathVariable Integer customerId, @Valid @RequestBody InvoiceRequest request) {
        return service.create(customerId, request);
    }

    @PutMapping("/{id}")
    public InvoiceResponse update(@PathVariable Integer customerId, @PathVariable Integer id,
                                  @Valid @RequestBody InvoiceRequest request) {
        return service.update(customerId, id, request);
    }

    @DeleteMapping("/{id}")
    @ResponseStatus(HttpStatus.NO_CONTENT)
    public void delete(@PathVariable Integer customerId, @PathVariable Integer id) {
        service.delete(customerId, id);
    }
}
