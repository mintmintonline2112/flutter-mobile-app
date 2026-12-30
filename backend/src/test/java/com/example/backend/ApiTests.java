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
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
@WithMockUser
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
                .andExpect(jsonPath("$.items[*].id", contains(binh)));

        int duc = customer("Hoàng Đức Long");
        for (String name : new String[] {"duc long", "Đức", "HOANG ĐUC"}) {
            mvc.perform(get("/api/customers").param("name", name))
                    .andExpect(jsonPath("$.items[*].id", contains(duc)));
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

        mvc.perform(get(url)).andExpect(jsonPath("$.page.items[*].id", contains(newest, middle, oldest)));
        mvc.perform(get(url + "/summary"))
                .andExpect(jsonPath("$.count").value(3)).andExpect(jsonPath("$.total").value(400.0));

        mvc.perform(get(url).param("status", "Paid")).andExpect(jsonPath("$.page.items[*].id", contains(middle)));
        mvc.perform(get(url).param("payment", "cash")).andExpect(jsonPath("$.page.items[*].id", contains(middle, oldest)));
        mvc.perform(get(url).param("total", "250")).andExpect(jsonPath("$.page.items[*].id", contains(newest)));

        // Khoảng ngày tính cả hai đầu, dùng chung được với điều kiện khác
        mvc.perform(get(url).param("from", "2026-01-01").param("to", "2026-02-01"))
                .andExpect(jsonPath("$.page.items[*].id", contains(middle, oldest)));
        mvc.perform(get(url).param("from", "2026-02-01")).andExpect(jsonPath("$.page.items[*].id", contains(newest, middle)));
        mvc.perform(get(url).param("to", "2026-02-01").param("status", "Paid"))
                .andExpect(jsonPath("$.page.items[*].id", contains(middle)));
        mvc.perform(get(url).param("from", "abc")).andExpect(status().isBadRequest());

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

    @Test
    void itemsDecideTotal() throws Exception {
        int an = customer("An");
        String url = "/api/customers/" + an + "/invoices";
        int id = create(url, """
                {"total":1,"payment":"Cash","status":"Sent","created":"2026-01-01","items":[
                  {"name":"Áo","quantity":2,"unitPrice":150.5},{"name":"Quần","quantity":1,"unitPrice":200}]}""");
        mvc.perform(get(url))
                .andExpect(jsonPath("$.page.items[0].total").value(501.0))
                .andExpect(jsonPath("$.page.items[0].items[*].name", contains("Áo", "Quần")));

        // Không gửi items thì giữ nguyên sản phẩm, gửi danh sách rỗng thì xóa hết
        String body = "{\"total\":70,\"payment\":\"Cash\",\"status\":\"Paid\",\"created\":\"2026-01-01\"%s}";
        mvc.perform(put(url + "/" + id).contentType(MediaType.APPLICATION_JSON).content(body.formatted("")))
                .andExpect(jsonPath("$.total").value(501.0)).andExpect(jsonPath("$.items.length()").value(2));
        mvc.perform(put(url + "/" + id).contentType(MediaType.APPLICATION_JSON)
                        .content(body.formatted(",\"items\":[]")))
                .andExpect(jsonPath("$.total").value(70)).andExpect(jsonPath("$.items.length()").value(0));

        for (String item : new String[] {
                "{\"name\":\" \",\"quantity\":1,\"unitPrice\":1}",
                "{\"name\":\"A\",\"quantity\":0,\"unitPrice\":1}",
                "{\"name\":\"A\",\"quantity\":1000000,\"unitPrice\":9999999999999}"}) {
            mvc.perform(put(url + "/" + id).contentType(MediaType.APPLICATION_JSON)
                            .content(body.formatted(",\"items\":[" + item + "]")))
                    .andExpect(status().isBadRequest());
        }

        create(url, body.formatted(",\"items\":[{\"name\":\"A\",\"quantity\":1,\"unitPrice\":1}]"));
        mvc.perform(delete("/api/customers/" + an)).andExpect(status().isNoContent());
    }

    @Test
    void overdue() throws Exception {
        int an = customer("An");
        LocalDate today = LocalDate.now();
        invoice(an, 100, "Cash", "Sent", today.minusDays(7).toString()); // hôm nay là hạn cuối
        int late = invoice(an, 200, "Cash", "Sent", today.minusDays(8).toString());
        int later = invoice(an, 300, "Cash", "Sent", today.minusDays(47).toString());
        invoice(an, 400, "Cash", "Paid", today.minusDays(90).toString());

        mvc.perform(get("/api/customers/" + an + "/invoices").param("overdue", "true"))
                .andExpect(jsonPath("$.page.items[*].id", contains(late, later)))
                .andExpect(jsonPath("$.page.items[*].daysLeft", contains(-1, -40)));
        mvc.perform(get("/api/dashboard"))
                .andExpect(jsonPath("$.overdue.count").value(2))
                .andExpect(jsonPath("$.overdue.total").value(500.0))
                .andExpect(jsonPath("$.overdue.longest[*].id", contains(later, late)));
    }

    @Test
    void dueDate() throws Exception {
        int an = customer("An");
        String url = "/api/customers/" + an + "/invoices";
        LocalDate today = LocalDate.now();
        String body = "{\"total\":70,\"payment\":\"Cash\",\"status\":\"%s\",\"created\":\"%s\"%s}";
        String due = ",\"dueDate\":\"%s\"";

        // Không chọn hạn thì mặc định 7 ngày
        int id = create(url, body.formatted("Sent", today, ""));
        mvc.perform(get(url))
                .andExpect(jsonPath("$.page.items[0].dueDate").value(today.plusDays(7).toString()))
                .andExpect(jsonPath("$.page.items[0].daysLeft").value(7));

        // Đổi hạn; lần sửa sau không gửi hạn thì giữ nguyên, thu tiền rồi thì không đếm ngày nữa
        mvc.perform(put(url + "/" + id).contentType(MediaType.APPLICATION_JSON)
                        .content(body.formatted("Sent", today.minusDays(20), due.formatted(today.minusDays(2)))))
                .andExpect(jsonPath("$.daysLeft").value(-2));
        mvc.perform(get("/api/dashboard")).andExpect(jsonPath("$.overdue.longest[0].days").value(2));
        mvc.perform(put(url + "/" + id).contentType(MediaType.APPLICATION_JSON)
                        .content(body.formatted("Paid", today.minusDays(20), "")))
                .andExpect(jsonPath("$.dueDate").value(today.minusDays(2).toString()))
                .andExpect(jsonPath("$.daysLeft").isEmpty());

        mvc.perform(post(url).contentType(MediaType.APPLICATION_JSON)
                        .content(body.formatted("Sent", today, due.formatted(today.minusDays(1)))))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Hạn thanh toán không được trước ngày tạo"));
        mvc.perform(post(url).contentType(MediaType.APPLICATION_JSON)
                        .content(body.formatted("Sent", today.plusDays(1), "")))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.message").value("Ngày tạo không được ở tương lai"));

        mvc.perform(delete("/api/customers/" + an)).andExpect(status().isNoContent());
    }

    @Test
    void paging() throws Exception {
        int[] ids = new int[5];
        for (int i = 0; i < ids.length; i++) {
            ids[i] = customer("Khách " + i);
        }
        // Có hay không có từ khóa đều phân trang giống nhau
        for (String name : new String[] {"", "khach"}) {
            mvc.perform(get("/api/customers").param("name", name).param("page", "1").param("size", "2"))
                    .andExpect(jsonPath("$.items[*].id", contains(ids[2], ids[1])))
                    .andExpect(jsonPath("$.total").value(5));
            // Trang vượt quá cuối thì trả về trang cuối
            mvc.perform(get("/api/customers").param("name", name).param("page", "99").param("size", "2"))
                    .andExpect(jsonPath("$.items[*].id", contains(ids[0])))
                    .andExpect(jsonPath("$.page").value(2));
        }

        for (int day = 1; day <= 3; day++) {
            invoice(ids[0], 100, "Cash", "Paid", "2026-01-0" + day);
        }
        // amount là tổng của mọi hóa đơn khớp bộ lọc, không chỉ trang đang xem
        mvc.perform(get("/api/customers/" + ids[0] + "/invoices").param("size", "2"))
                .andExpect(jsonPath("$.page.items.length()").value(2))
                .andExpect(jsonPath("$.page.total").value(3))
                .andExpect(jsonPath("$.amount").value(300.0));
    }
}
