package com.sweetlab.backend.dto.response;

import java.math.BigDecimal;

/** Current cart price for one variant. Reading a quote never reserves a unit. */
public record FlashSaleQuote(Long saleId, Long variantId, BigDecimal unitPrice, int remaining) {
    public boolean covers(int quantity) {
        return quantity > 0 && quantity <= remaining;
    }
}
