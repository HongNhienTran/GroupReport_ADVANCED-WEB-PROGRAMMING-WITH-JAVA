package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * Response returned when creating a PayOS VietQR payment link for an order.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class PayOsPaymentLinkResponse {

    private Long orderId;
    private String orderCode;
    private Long payosOrderCode;
    private BigDecimal amount;
    private String checkoutUrl;
    private String qrCode;
    private String status;
}
