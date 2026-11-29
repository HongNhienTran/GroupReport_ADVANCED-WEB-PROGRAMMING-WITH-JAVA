package com.sweetlab.backend.dto.response;

import java.math.BigDecimal;

public record VoucherQuote(Long voucherId, String code, BigDecimal subtotal,
                           BigDecimal discountAmount, BigDecimal amountAfterDiscount) {}
