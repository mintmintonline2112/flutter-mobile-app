package com.example.backend;

import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.options;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.header;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

import com.jayway.jsonpath.JsonPath;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.ResultActions;
import org.springframework.transaction.annotation.Transactional;

@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class AuthTests {

    @Autowired
    MockMvc mvc;

    private ResultActions send(String action, String username, String password) throws Exception {
        return mvc.perform(post("/api/auth/" + action).contentType(MediaType.APPLICATION_JSON)
                .content("{\"username\":\"%s\",\"password\":\"%s\"}".formatted(username, password)));
    }

    private static String token(ResultActions result) throws Exception {
        return "Bearer " + JsonPath.read(result.andReturn().getResponse().getContentAsString(), "$.token");
    }

    @Test
    void setupLoginLogout() throws Exception {
        for (String url : new String[] {"/api/customers", "/api/customers/1/invoices", "/api/dashboard"}) {
            mvc.perform(get(url)).andExpect(status().isUnauthorized())
                    .andExpect(jsonPath("$.message").value("Bạn cần đăng nhập"));
        }
        mvc.perform(get("/api/auth/status")).andExpect(jsonPath("$.needsSetup").value(true));
        send("setup", "chu", "ngan").andExpect(status().isBadRequest());

        String first = token(send("setup", "chu", "mat-khau-dai").andExpect(status().isCreated()));
        mvc.perform(get("/api/customers").header("Authorization", first)).andExpect(status().isOk());

        // Chỉ tạo được một lần
        mvc.perform(get("/api/auth/status")).andExpect(jsonPath("$.needsSetup").value(false));
        send("setup", "ke-gian", "mat-khau-dai").andExpect(status().isConflict());

        String second = token(send("login", "chu", "mat-khau-dai").andExpect(status().isOk()));
        mvc.perform(post("/api/auth/logout").header("Authorization", second)).andExpect(status().isNoContent());
        mvc.perform(get("/api/customers").header("Authorization", second)).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/customers").header("Authorization", first)).andExpect(status().isOk());
        mvc.perform(get("/api/customers").header("Authorization", "Bearer sai")).andExpect(status().isUnauthorized());
    }

    @Test
    void blocksGuessing() throws Exception {
        send("setup", "bi-do", "mat-khau-dai").andExpect(status().isCreated());
        for (int i = 0; i < 5; i++) {
            send("login", "bi-do", "sai").andExpect(status().isUnauthorized());
        }
        send("login", "bi-do", "mat-khau-dai").andExpect(status().isTooManyRequests());
    }

    @Test
    void browserPreflight() throws Exception {
        mvc.perform(options("/api/customers").header("Origin", "http://localhost:5000")
                        .header("Access-Control-Request-Method", "GET")
                        .header("Access-Control-Request-Headers", "authorization"))
                .andExpect(status().isOk())
                .andExpect(header().string("Access-Control-Allow-Origin", "http://localhost:5000"));
        mvc.perform(options("/api/customers").header("Origin", "http://evil.example")
                        .header("Access-Control-Request-Method", "GET"))
                .andExpect(status().isForbidden());
    }
}
