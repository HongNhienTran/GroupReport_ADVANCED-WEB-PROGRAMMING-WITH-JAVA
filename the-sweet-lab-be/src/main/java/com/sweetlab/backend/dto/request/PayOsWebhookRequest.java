package com.sweetlab.backend.dto.request;

import lombok.*;

import java.util.Map;

/**
 * Webhook payload sent by PayOS server when a bank transfer transaction completes.
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class PayOsWebhookRequest {

    private String code;
    private String desc;
    private Boolean success;
    private Map<String, Object> data;
    private String signature;
}
