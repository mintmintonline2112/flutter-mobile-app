package com.example.backend;

import static org.hamcrest.Matchers.contains;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.delete;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.put;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class ApiTests {

    @Autowired
    MockMvc mvc;

    private int create(String url, String json) throws Exception {
        String body = mvc.perform(post(url).contentType(MediaType.APPLICATION_JSON).content(json))
                .andExpect(status().isCreated())
                .andReturn().getResponse().getContentAsString(StandardCharsets.UTF_8);
        return JsonPath.read(body, "$.id");
    }

    private int customer(String name) throws Exception {
        return create("/api/customers", """
                {"name":"%s","address":"HN","phone":"0901"}""".formatted(name));
    }

    private int invoice(int customer, int total, String payment, String status, String created) throws Exception {
        return create("/api/customers/" + customer + "/invoices", """
                {"total":%d,"payment":"%s","status":"%s","created":"%s"}"""
                .formatted(total, payment, status, created));
    }

    @Test
    void customerCrudAndSearch() throws Exception {
        int an = customer("Nguyen An");
        int binh = customer("Tran Binh");

        mvc.perform(get("/api/customers").param("name", "BINH"))
                .andExpect(jsonPath("$[*].id", contains(binh)));

        int duc = customer("Hoàng Đức Long");
        for (String name : new String[] {"duc long", "Đức", "HOANG ĐUC"}) {
            mvc.perform(get("/api/customers").param("name", name))
                    .andExpect(jsonPath("$[*].id", contains(duc)));
        }

        mvc.perform(put("/api/customers/" + an).contentType(MediaType.APPLICATION_JSON)
                        .content("{\"name\":\"Le Cuong\"}"))
                .andExpect(status().isOk()).andExpect(jsonPath("$.name").value("Le Cuong"));

        invoice(an, 100, "Cash", "Paid", "2026-01-01");
        mvc.perform(delete("/api/customers/" + an)).andExpect(status().isNoContent());
        mvc.perform(get("/api/customers/" + an + "/invoices")).andExpect(status().isNotFound());

        mvc.perform(post("/api/customers").contentType(MediaType.APPLICATION_JSON).content("{\"name\":\" \"}"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Tên không được để trống"));
    }

    @Test
    void invoiceCrudSummaryAndSearch() throws Exception {
        int an = customer("An");
        int other = customer("Other");
        String url = "/api/customers/" + an + "/invoices";

        mvc.perform(get(url + "/summary"))
                .andExpect(jsonPath("$.count").value(0)).andExpect(jsonPath("$.total").value(0));

        int middle = invoice(an, 100, "Cash", "Paid", "2026-02-01");
        int newest = invoice(an, 250, "Card", "Sent", "2026-03-01");
        int oldest = invoice(an, 50, "Cash", "Canceled", "2026-01-01");
        invoice(other, 999, "Cash", "Paid", "2026-04-01");

        mvc.perform(get(url)).andExpect(jsonPath("$[*].id", contains(newest, middle, oldest)));
        mvc.perform(get(url + "/summary"))
                .andExpect(jsonPath("$.count").value(3)).andExpect(jsonPath("$.total").value(400.0));

        mvc.perform(get(url).param("status", "Paid")).andExpect(jsonPath("$[*].id", contains(middle)));
        mvc.perform(get(url).param("payment", "cash")).andExpect(jsonPath("$[*].id", contains(middle, oldest)));
        mvc.perform(get(url).param("total", "250")).andExpect(jsonPath("$[*].id", contains(newest)));

        mvc.perform(get(url).param("status", "Unknown"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Dữ liệu gửi lên không hợp lệ"));

        mvc.perform(put(url + "/" + middle).contentType(MediaType.APPLICATION_JSON).content("""
                        {"total":120,"payment":"Card","status":"Sent","created":"2026-02-02"}"""))
                .andExpect(status().isOk()).andExpect(jsonPath("$.status").value("Sent"));

        // Không được sửa/xóa hóa đơn qua khách hàng khác
        mvc.perform(delete("/api/customers/" + other + "/invoices/" + middle)).andExpect(status().isNotFound());
        mvc.perform(delete(url + "/" + middle)).andExpect(status().isNoContent());
        mvc.perform(get(url + "/summary")).andExpect(jsonPath("$.count").value(2));

        mvc.perform(post(url).contentType(MediaType.APPLICATION_JSON).content("""
                        {"total":1,"payment":"Cash","status":"Unknown","created":"2026-02-02"}"""))
                .andExpect(status().isBadRequest());
    }

    @Test
    void dashboard() throws Exception {
        int an = customer("An");
        int binh = customer("Binh");
        String today = LocalDate.now().toString();
        invoice(an, 100, "Cash", "Paid", today);
        invoice(an, 900, "Cash", "Canceled", today);
        invoice(binh, 300, "Cash", "Sent", today);
        invoice(binh, 50, "Cash", "Paid", LocalDate.now().minusYears(1).toString());

        mvc.perform(get("/api/dashboard"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.customerCount").value(2))
                .andExpect(jsonPath("$.invoiceCount").value(4))
                .andExpect(jsonPath("$.revenue").value(150.0))
                .andExpect(jsonPath("$.pending").value(300.0))
                .andExpect(jsonPath("$.byStatus[*].status", contains("Sent", "Paid", "Canceled")))
                .andExpect(jsonPath("$.byMonth.length()").value(6))
                .andExpect(jsonPath("$.byMonth[5].revenue").value(100.0))
                .andExpect(jsonPath("$.topCustomers[*].id", contains(binh, an)))
                .andExpect(jsonPath("$.topCustomers[1].total").value(100.0));
    }
}
