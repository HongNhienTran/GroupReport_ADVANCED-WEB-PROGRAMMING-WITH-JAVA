package com.sweetlab.backend.dto.response;

import com.fasterxml.jackson.annotation.JsonInclude;
import com.sweetlab.backend.enums.PaymentMethod;
import com.sweetlab.backend.enums.PaymentStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDateTime;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
@JsonInclude(JsonInclude.Include.NON_NULL)
public class PaymentResponse {

    private Long id;
    private String transactionCode;
    private PaymentMethod method;
    private PaymentStatus status;
    private BigDecimal amount;
    private LocalDateTime paidAt;
    private String checkoutUrl;
    private String qrCode;
}
