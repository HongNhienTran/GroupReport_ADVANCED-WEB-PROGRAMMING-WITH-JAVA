package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.FlashSaleRequest;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.repository.*;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.CsvSource;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

import static com.sweetlab.backend.enums.FlashSaleStatus.*;
import static org.assertj.core.api.Assertions.*;
import static org.mockito.Mockito.*;

class FlashSaleServiceImplTest {
    private final LocalDateTime start = LocalDateTime.now().plusDays(1);
    private final LocalDateTime end = start.plusHours(1);
    private final FlashSaleRepository sales = mock(FlashSaleRepository.class);
    private final FlashSaleItemRepository items = mock(FlashSaleItemRepository.class);
    private final FlashSaleServiceImpl service = new FlashSaleServiceImpl(sales, items);

    @Test void clockBoundaries() {
        assertThat(FlashSaleServiceImpl.status(UPCOMING, start, end, start.minusNanos(1))).isEqualTo(UPCOMING);
        assertThat(FlashSaleServiceImpl.status(UPCOMING, start, end, start)).isEqualTo(ACTIVE);
        assertThat(FlashSaleServiceImpl.status(ACTIVE, start, end, end)).isEqualTo(ENDED);
    }

    @Test void terminalStatesAreNotReactivated() {
        assertThat(FlashSaleServiceImpl.status(CANCELLED, start, end, start)).isEqualTo(CANCELLED);
        assertThat(FlashSaleServiceImpl.status(ENDED, start, end, start)).isEqualTo(ENDED);
    }

    @ParameterizedTest @CsvSource({"0,false","-1,false","99.99,true","100,false","101,false"})
    void priceMustBeBelowNormalPrice(BigDecimal price, boolean valid) {
        assertThat(FlashSaleServiceImpl.validPrice(price, new BigDecimal("100"))).isEqualTo(valid);
    }

    @Test void rejectsZeroLengthWindow() {
        assertThatThrownBy(() -> service.create(new FlashSaleRequest("QA", start, start, List.of())))
                .isInstanceOf(BadRequestException.class);
        verifyNoInteractions(sales, items);
    }

    @Test void rejectsDuplicateVariant() {
        var item = new FlashSaleRequest.Item(1L, BigDecimal.TEN, BigDecimal.ONE);
        assertThatThrownBy(() -> service.create(new FlashSaleRequest("QA", start, end, List.of(item, item))))
                .isInstanceOf(BadRequestException.class);
        verifyNoInteractions(sales, items);
    }

    @Test void rejectsNonPositivePurchaseQuantity() {
        assertThatThrownBy(() -> service.claimForCheckout(1L, 1L, 0)).isInstanceOf(BadRequestException.class);
        verifyNoInteractions(items);
    }
}
