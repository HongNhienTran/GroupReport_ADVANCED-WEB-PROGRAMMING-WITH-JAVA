package com.sweetlab.backend.controller;

import com.sweetlab.backend.security.*;
import com.sweetlab.backend.service.VoucherService;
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

@WebMvcTest(VoucherController.class)
@Import({SecurityConfig.class, RestAuthenticationEntryPoint.class, RestAccessDeniedHandler.class})
class VoucherAccessTest {
    @Autowired MockMvc mvc;
    @MockitoBean VoucherService vouchers;
    @MockitoBean JwtService jwt;
    @MockitoBean CustomUserDetailsService users;

    @Test void guestCannotPreviewOrManage() throws Exception {
        mvc.perform(post("/api/v1/vouchers/validate")).andExpect(status().isUnauthorized());
        mvc.perform(get("/api/v1/admin/vouchers")).andExpect(status().isUnauthorized());
    }

    @Test @WithMockUser(roles = "CUSTOMER")
    void customerCanPreviewButCannotManage() throws Exception {
        mvc.perform(post("/api/v1/vouchers/validate").contentType(MediaType.APPLICATION_JSON)
                .content("{\"code\":\"SWEET\",\"subtotal\":100}")).andExpect(status().isOk());
        String path = "/api/v1/admin/vouchers";
        mvc.perform(get(path)).andExpect(status().isForbidden());
        mvc.perform(post(path)).andExpect(status().isForbidden());
        mvc.perform(put(path + "/1")).andExpect(status().isForbidden());
        mvc.perform(delete(path + "/1")).andExpect(status().isForbidden());
    }

    @Test @WithMockUser(roles = "ADMIN")
    void rejectsFractionalUsageLimit() throws Exception {
        mvc.perform(post("/api/v1/admin/vouchers").contentType(MediaType.APPLICATION_JSON)
                .content("{\"usageLimit\":1.5}")).andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.errors.usageLimit").exists());
    }

    @Test @WithMockUser(roles = "ADMIN")
    void adminCanListAndBadRequestsHaveFieldErrors() throws Exception {
        mvc.perform(get("/api/v1/admin/vouchers")).andExpect(status().isOk());
        mvc.perform(post("/api/v1/admin/vouchers").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.errors.code").exists());
        mvc.perform(post("/api/v1/vouchers/validate").contentType(MediaType.APPLICATION_JSON)
                .content("{\"code\":\"  \",\"subtotal\":-0.01}"))
                .andExpect(status().isBadRequest()).andExpect(jsonPath("$.errors.subtotal").exists());
    }
}
