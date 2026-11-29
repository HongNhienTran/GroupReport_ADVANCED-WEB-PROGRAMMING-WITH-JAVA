package com.sweetlab.backend;

import com.sweetlab.backend.dto.request.VoucherRequest;
import com.sweetlab.backend.dto.response.VoucherResponse;
import com.sweetlab.backend.enums.DiscountType;
import com.sweetlab.backend.exception.AppException;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.service.VoucherService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.condition.EnabledIfEnvironmentVariable;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.test.autoconfigure.web.servlet.AutoConfigureMockMvc;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.http.MediaType;
import com.fasterxml.jackson.databind.ObjectMapper;
import org.springframework.transaction.IllegalTransactionStateException;
import org.springframework.transaction.support.TransactionTemplate;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;
import java.util.concurrent.*;

import static org.assertj.core.api.Assertions.*;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.user;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.*;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

// Opt in only with a disposable voucher_qa database. Pin the datasource to the validated URL.
@EnabledIfEnvironmentVariable(named = "VOUCHER_TEST_JDBC_URL", matches = "jdbc:mariadb://127[.]0[.]0[.]1:[0-9]+/voucher_qa")
@SpringBootTest(properties = "spring.datasource.url=${VOUCHER_TEST_JDBC_URL}")
@AutoConfigureMockMvc
class VoucherDatabaseTest {
    @Autowired VoucherService service;
    @Autowired TransactionTemplate tx;
    @Autowired MockMvc mvc;
    @Autowired ObjectMapper json;

    private final String suffix = UUID.randomUUID().toString().toUpperCase(java.util.Locale.ROOT);

    private VoucherRequest request(String code) {
        return new VoucherRequest(code, "QA", DiscountType.FIXED_AMOUNT, BigDecimal.TEN, null, null,
                LocalDateTime.now().minusHours(1), LocalDateTime.now().plusHours(1), BigDecimal.ONE, true);
    }

    @Test void duplicateCodeAndAdminLifecycle() {
        var created = service.create(request(" mixed" + suffix + " "));
        assertThat(created.code()).isEqualTo("MIXED" + suffix);
        assertThatThrownBy(() -> service.create(request("mixed" + suffix))).isInstanceOfSatisfying(AppException.class,
                ex -> assertThat(ex.getStatus().value()).isEqualTo(409));
        service.disable(created.id());
        assertThatThrownBy(() -> service.validate(" MIXED" + suffix + " ", BigDecimal.TEN)).isInstanceOf(BadRequestException.class);
        assertThat(service.update(created.id(), request("mixed" + suffix)).enabled()).isTrue();
        assertThat(service.list()).extracting(VoucherResponse::id).contains(created.id());
    }

    @Test void adminFormAndCustomerPreviewRoundTrip() throws Exception {
        String path = "/api/v1/admin/vouchers";
        String code = "WEB" + suffix;
        String body = json.writeValueAsString(request(code));
        String created = mvc.perform(post(path).with(user("admin").roles("ADMIN"))
                        .contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isCreated()).andExpect(jsonPath("$.data.status").value("ACTIVE"))
                .andReturn().getResponse().getContentAsString();
        String itemPath = path + "/" + json.readTree(created).at("/data/id").asLong();
        String preview = json.writeValueAsString(java.util.Map.of("code", code, "subtotal", "25.00"));
        for (int i = 0; i < 2; i++) {
            mvc.perform(post("/api/v1/vouchers/validate").with(user("buyer").roles("CUSTOMER"))
                            .contentType(MediaType.APPLICATION_JSON).content(preview))
                    .andExpect(status().isOk()).andExpect(jsonPath("$.data.discountAmount").value(10.0))
                    .andExpect(jsonPath("$.data.amountAfterDiscount").value(15.0));
        }
        mvc.perform(get(itemPath).with(user("admin").roles("ADMIN"))).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.usedCount").value(0));
        mvc.perform(delete(itemPath).with(user("admin").roles("ADMIN"))).andExpect(status().isOk());
        mvc.perform(post("/api/v1/vouchers/validate").with(user("buyer").roles("CUSTOMER"))
                        .contentType(MediaType.APPLICATION_JSON).content(preview)).andExpect(status().isBadRequest());
        mvc.perform(put(itemPath).with(user("admin").roles("ADMIN"))
                        .contentType(MediaType.APPLICATION_JSON).content(body)).andExpect(status().isOk())
                .andExpect(jsonPath("$.data.enabled").value(true));
    }

    @Test void requiresOrderTransactionAndRollsBackWithIt() {
        var created = service.create(request("ROLLBACK" + suffix));
        assertThatThrownBy(() -> service.redeemForCheckout("ROLLBACK" + suffix, BigDecimal.TEN))
                .isInstanceOf(IllegalTransactionStateException.class);
        tx.executeWithoutResult(s -> {
            service.redeemForCheckout("ROLLBACK" + suffix, BigDecimal.TEN);
            s.setRollbackOnly();
        });
        assertThat(service.get(created.id()).usedCount()).isZero();
    }

    @Test void concurrentOrdersCannotBothTakeLastUse() throws Exception {
        var created = service.create(request("LAST" + suffix));
        var gate = new CountDownLatch(2);
        Callable<Boolean> checkout = () -> {
            gate.countDown();
            if (!gate.await(10, TimeUnit.SECONDS)) throw new TimeoutException();
            try {
                tx.executeWithoutResult(s -> service.redeemForCheckout("LAST" + suffix, BigDecimal.TEN));
                return true;
            } catch (BadRequestException ex) {
                assertThat(ex.getMessage()).contains("hết lượt");
                return false;
            }
        };
        try (var pool = Executors.newFixedThreadPool(2)) {
            var results = pool.invokeAll(List.of(checkout, checkout), 20, TimeUnit.SECONDS);
            assertThat(List.of(results.get(0).get(), results.get(1).get())).containsExactlyInAnyOrder(true, false);
        }
        assertThat(service.get(created.id()).usedCount()).isOne();
    }

    @Test void checkoutRechecksEvenIfItPreviouslyReadTheVoucher() {
        var created = service.create(request("ALREADY_READ" + suffix));
        var otherOrder = new TransactionTemplate(tx.getTransactionManager());
        otherOrder.setPropagationBehavior(TransactionTemplate.PROPAGATION_REQUIRES_NEW);
        assertThatThrownBy(() -> tx.executeWithoutResult(outer -> {
            service.get(created.id());
            otherOrder.executeWithoutResult(inner -> service.redeemForCheckout("ALREADY_READ" + suffix, BigDecimal.TEN));
            service.redeemForCheckout("ALREADY_READ" + suffix, BigDecimal.TEN);
        })).isInstanceOfSatisfying(AppException.class, error -> {
            // A current read sees exhaustion. A stale snapshot must abort the order and allow a retry.
            if (error.getStatus().value() == 409) {
                assertThat(error).hasMessageContaining("thử lại giao dịch");
            } else {
                assertThat(error).isInstanceOf(BadRequestException.class).hasMessageContaining("hết lượt");
            }
        });
        assertThatThrownBy(() -> tx.executeWithoutResult(s ->
                service.redeemForCheckout("ALREADY_READ" + suffix, BigDecimal.TEN)))
                .isInstanceOf(BadRequestException.class).hasMessageContaining("hết lượt");
        assertThat(service.get(created.id()).usedCount()).isOne();
    }
}
