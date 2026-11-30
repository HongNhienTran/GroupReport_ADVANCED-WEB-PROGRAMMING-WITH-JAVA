package com.sweetlab.backend.config;

import lombok.Getter;
import lombok.Setter;
import org.springframework.boot.context.properties.ConfigurationProperties;
import org.springframework.stereotype.Component;

/**
 * PayOS payment gateway configuration loaded from application.yml / .env.
 */
@Getter
@Setter
@Component
@ConfigurationProperties(prefix = "payos")
public class PayOsProperties {

    private String clientId;
    private String apiKey;
    private String checksumKey;
    private String baseUrl = "https://api-merchant.payos.vn";
    private String returnUrl = "http://localhost:5173/orders";
    private String cancelUrl = "http://localhost:5173/orders";

    public boolean isConfigured() {
        return clientId != null && !clientId.isBlank()
                && apiKey != null && !apiKey.isBlank()
                && checksumKey != null && !checksumKey.isBlank();
    }
}
