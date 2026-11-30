package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.VoucherRequest;
import com.sweetlab.backend.entity.Voucher;
import com.sweetlab.backend.enums.DiscountType;
import com.sweetlab.backend.enums.VoucherStatus;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.repository.VoucherRepository;
import jakarta.persistence.EntityManager;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Optional;

import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;

class VoucherServiceImplTest {
    private final VoucherRepository repository = mock(VoucherRepository.class);
    private final VoucherServiceImpl service = new VoucherServiceImpl(repository, mock(EntityManager.class));
    private final LocalDateTime now = LocalDateTime.now();
    private final Voucher voucher = Voucher.builder().id(1L).code("SWEET").title("Sweet")
            .discountType(DiscountType.PERCENTAGE).discountValue(BigDecimal.TEN).usageLimit(2)
            .startDate(now.minusDays(1)).endDate(now.plusDays(1)).build();

    @BeforeEach
    void setUp() {
        when(repository.findByCode("SWEET")).thenReturn(Optional.of(voucher));
    }

    @ParameterizedTest
    @CsvSource({
            "PERCENTAGE,10,150000,,15000",
            "PERCENTAGE,25,100000,12000,12000",
            "PERCENTAGE,12.5,100.04,,12.51",
            "PERCENTAGE,100,100,,100",
            "FIXED_AMOUNT,30000,100000,,30000",
            "FIXED_AMOUNT,30000,15000,,15000",
            "FIXED_AMOUNT,30000,0,,0"
    })
    void quotesWithoutConsuming(DiscountType type, BigDecimal value, BigDecimal subtotal, BigDecimal cap, BigDecimal expected) {
        voucher.setDiscountType(type);
        voucher.setDiscountValue(value);
        voucher.setMaxDiscountAmount(cap);
        for (int i = 0; i < 3; i++) {
            var quote = service.validate(" sweet ", subtotal);
            assertThat(quote.discountAmount()).isEqualByComparingTo(expected);
            assertThat(quote.amountAfterDiscount()).isEqualByComparingTo(subtotal.subtract(expected));
        }
        assertThat(voucher.getUsedCount()).isZero();
        verify(repository, never()).lockByCode(anyString());
    }

    @Test void unknownCode() {
        assertThatThrownBy(() -> service.validate("MISSING", BigDecimal.TEN)).isInstanceOf(ResourceNotFoundException.class);
    }

    @Test void togglePreservesUsageAndDates() {
        when(repository.lockById(1L)).thenReturn(Optional.of(voucher));
        when(repository.saveAndFlush(voucher)).thenReturn(voucher);
        voucher.setUsedCount(1);
        var end = voucher.getEndDate();
        var start = voucher.getStartDate();
        assertThat(service.setEnabled(1L, false).enabled()).isFalse();
        assertThat(service.setEnabled(1L, true).enabled()).isTrue();
        assertThat(voucher.getUsedCount()).isEqualTo(1);
        assertThat(voucher.getEndDate()).isEqualTo(end);
        assertThat(voucher.getStartDate()).isEqualTo(start);
    }

    @Test void disabled() {
        voucher.setEnabled(false);
        rejected("vô hiệu hóa");
    }

    @Test void upcoming() {
        voucher.setStartDate(now.plusHours(1));
        rejected("chưa bắt đầu");
    }

    @Test void expired() {
        voucher.setEndDate(now.minusSeconds(1));
        rejected("hết hạn");
    }

    @Test void exhausted() {
        voucher.setUsedCount(2);
        rejected("hết lượt");
    }

    @Test void minimumIsInclusive() {
        voucher.setMinOrderAmount(new BigDecimal("10.01"));
        rejected("tối thiểu");
        assertThat(service.validate("SWEET", new BigDecimal("10.01")).discountAmount()).isEqualByComparingTo("1.00");
    }

    @Test void startInclusiveEndExclusive() {
        assertThat(voucher.statusAt(voucher.getStartDate())).isEqualTo(VoucherStatus.ACTIVE);
        assertThat(voucher.statusAt(voucher.getEndDate())).isEqualTo(VoucherStatus.EXPIRED);
    }

    @Test void lockedCheckoutRevalidatesLastUse() {
        when(repository.lockByCode("SWEET")).thenReturn(Optional.of(voucher));
        voucher.setUsedCount(1);
        service.redeemForCheckout("SWEET", BigDecimal.TEN);
        assertThatThrownBy(() -> service.redeemForCheckout("SWEET", BigDecimal.TEN)).hasMessageContaining("hết lượt");
        assertThat(voucher.getUsedCount()).isEqualTo(2);
    }

    @Test void reversedDatesRejected() {
        assertThatThrownBy(() -> service.create(request(now, now, BigDecimal.TEN, 1)))
                .isInstanceOf(BadRequestException.class);
    }

    @Test void percentageAboveHundredRejected() {
        assertThatThrownBy(() -> service.create(request(now, now.plusDays(1), new BigDecimal("100.01"), 1)))
                .isInstanceOf(BadRequestException.class);
    }

    @Test void limitCannotFallBelowUsedCount() {
        voucher.setUsedCount(2);
        when(repository.lockById(1L)).thenReturn(Optional.of(voucher));
        assertThatThrownBy(() -> service.update(1L, request(now, now.plusDays(1), BigDecimal.ONE, 1)))
                .hasMessageContaining("lượt đã dùng");
    }

    private VoucherRequest request(LocalDateTime start, LocalDateTime end, BigDecimal value, int limit) {
        return new VoucherRequest("SWEET", "Sweet", DiscountType.PERCENTAGE, value, null, null, start, end, BigDecimal.valueOf(limit), true);
    }

    private void rejected(String message) {
        assertThatThrownBy(() -> service.validate("SWEET", BigDecimal.TEN)).isInstanceOf(BadRequestException.class)
                .hasMessageContaining(message);
    }
}
