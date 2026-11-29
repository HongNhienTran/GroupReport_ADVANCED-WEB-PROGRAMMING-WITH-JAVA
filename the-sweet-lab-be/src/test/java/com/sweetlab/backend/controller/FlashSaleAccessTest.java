package com.sweetlab.backend.controller;

import com.sweetlab.backend.security.*;
import com.sweetlab.backend.service.FlashSaleService;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.autoconfigure.web.servlet.WebMvcTest;
import org.springframework.context.annotation.Import;
import org.springframework.http.MediaType;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.context.bean.override.mockito.MockitoBean;
import org.springframework.test.web.servlet.MockMvc;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

@WebMvcTest(FlashSaleController.class)
@Import({SecurityConfig.class, RestAuthenticationEntryPoint.class, RestAccessDeniedHandler.class})
class FlashSaleAccessTest {
    @Autowired MockMvc mvc;
    @MockitoBean FlashSaleService sales;
    @MockitoBean JwtService jwt;
    @MockitoBean CustomUserDetailsService users;
    private final String admin = "/api/v1/admin/flash-sales";

    @Test void publicReadAndProtectedAdmin() throws Exception {
        mvc.perform(get("/api/v1/flash-sales/active")).andExpect(status().isOk());
        mvc.perform(get("/api/v1/flash-sales/1/items")).andExpect(status().isOk());
        mvc.perform(get(admin)).andExpect(status().isUnauthorized());
        mvc.perform(post(admin + "/1/reactivate")).andExpect(status().isUnauthorized());
    }

    @Test @WithMockUser(roles = "CUSTOMER") void customerCannotManage() throws Exception {
        mvc.perform(get(admin)).andExpect(status().isForbidden());
        mvc.perform(post(admin)).andExpect(status().isForbidden());
        mvc.perform(put(admin + "/1")).andExpect(status().isForbidden());
        mvc.perform(delete(admin + "/1")).andExpect(status().isForbidden());
        mvc.perform(post(admin + "/1/reactivate")).andExpect(status().isForbidden());
    }

    @Test @WithMockUser(roles = "ADMIN") void adminCanReadButMustSupplyValidItems() throws Exception {
        mvc.perform(get(admin)).andExpect(status().isOk());
        mvc.perform(post(admin).contentType(MediaType.APPLICATION_JSON).content("""
                {"title":"QA","startTime":"2030-01-01T00:00","endTime":"2030-01-02T00:00",
                 "items":[{"variantId":1,"flashSalePrice":0,"quantityLimit":1.5}]}
                """)).andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors['items[0].flashSalePrice']").exists())
                .andExpect(jsonPath("$.errors['items[0].quantityLimit']").exists());
    }
}
