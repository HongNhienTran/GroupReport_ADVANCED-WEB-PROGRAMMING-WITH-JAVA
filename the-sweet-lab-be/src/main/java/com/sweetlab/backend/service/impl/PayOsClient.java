package com.sweetlab.backend.service.impl;

import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.sweetlab.backend.config.PayOsProperties;
import com.sweetlab.backend.exception.BadRequestException;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.*;

/**
 * Lightweight PayOS v2 REST client using Spring {@link RestClient} and Java HMAC-SHA256.
 */
@Slf4j
@Component
@RequiredArgsConstructor
public class PayOsClient {

    private final PayOsProperties properties;
    private final ObjectMapper objectMapper;

    public PayOsLinkData createPaymentLink(
            long payosOrderCode,
            long amountVnd,
            String description,
            String buyerName,
            String buyerPhone,
            String buyerAddress,
            List<Map<String, Object>> items
    ) {
        ensureConfigured();

        String safeDesc = sanitizeDescription(description);
        String returnUrl = properties.getReturnUrl();
        String cancelUrl = properties.getCancelUrl();

        String signPayload = String.format(
                "amount=%d&cancelUrl=%s&description=%s&orderCode=%d&returnUrl=%s",
                amountVnd, cancelUrl, safeDesc, payosOrderCode, returnUrl
        );
        String signature = hmacSha256Hex(signPayload, properties.getChecksumKey());

        Map<String, Object> body = new LinkedHashMap<>();
        body.put("orderCode", payosOrderCode);
        body.put("amount", amountVnd);
        body.put("description", safeDesc);
        if (buyerName != null && !buyerName.isBlank()) {
            body.put("buyerName", buyerName);
        }
        if (buyerPhone != null && !buyerPhone.isBlank()) {
            body.put("buyerPhone", buyerPhone);
        }
        if (buyerAddress != null && !buyerAddress.isBlank()) {
            body.put("buyerAddress", buyerAddress);
        }
        if (items != null && !items.isEmpty()) {
            body.put("items", items);
        }
        body.put("cancelUrl", cancelUrl);
        body.put("returnUrl", returnUrl);
        body.put("signature", signature);

        try {
            String rawResponse = buildRestClient()
                    .post()
                    .uri("/v2/payment-requests")
                    .contentType(MediaType.APPLICATION_JSON)
                    .body(body)
                    .retrieve()
                    .body(String.class);

            JsonNode root = objectMapper.readTree(rawResponse);
            String code = root.path("code").asText("");
            if (!"00".equals(code)) {
                String desc = root.path("desc").asText("Không thể tạo link thanh toán PayOS");
                throw new BadRequestException("PayOS lỗi (" + code + "): " + desc);
            }

            JsonNode data = root.path("data");
            return new PayOsLinkData(
                    data.path("orderCode").asLong(payosOrderCode),
                    data.path("checkoutUrl").asText(null),
                    data.path("qrCode").asText(null),
                    data.path("status").asText("PENDING")
            );
        } catch (BadRequestException ex) {
            throw ex;
        } catch (Exception ex) {
            log.error("Failed to create PayOS payment link for orderCode={}", payosOrderCode, ex);
            throw new BadRequestException("Không thể kết nối cổng thanh toán PayOS: " + ex.getMessage());
        }
    }

    public PayOsPaymentInfo getPaymentInfo(long payosOrderCode) {
        ensureConfigured();
        try {
            String rawResponse = buildRestClient()
                    .get()
                    .uri("/v2/payment-requests/{orderCode}", payosOrderCode)
                    .retrieve()
                    .body(String.class);

            JsonNode root = objectMapper.readTree(rawResponse);
            String code = root.path("code").asText("");
            if (!"00".equals(code)) {
                String desc = root.path("desc").asText("Không thể tra cứu giao dịch PayOS");
                throw new BadRequestException("PayOS lỗi (" + code + "): " + desc);
            }

            JsonNode data = root.path("data");
            return new PayOsPaymentInfo(
                    data.path("orderCode").asLong(payosOrderCode),
                    data.path("status").asText("PENDING"),
                    data.path("amount").asLong(0L)
            );
        } catch (BadRequestException ex) {
            throw ex;
        } catch (Exception ex) {
            log.error("Failed to query PayOS payment info for orderCode={}", payosOrderCode, ex);
            throw new BadRequestException("Không thể xác thực giao dịch với PayOS: " + ex.getMessage());
        }
    }

    /**
     * Verifies PayOS webhook HMAC-SHA256 signature computed over alphabetically sorted {@code data} keys.
     */
    public boolean verifyWebhookSignature(Map<String, Object> data, String signature) {
        if (!properties.isConfigured() || data == null || signature == null || signature.isBlank()) {
            return false;
        }
        TreeMap<String, Object> sorted = new TreeMap<>(data);
        StringBuilder sb = new StringBuilder();
        boolean first = true;
        for (Map.Entry<String, Object> entry : sorted.entrySet()) {
            if (!first) {
                sb.append('&');
            }
            first = false;
            String value = stringifyWebhookValue(entry.getValue());
            sb.append(entry.getKey()).append('=').append(value);
        }

        String expected = hmacSha256Hex(sb.toString(), properties.getChecksumKey());
        return MessageDigest.isEqual(
                expected.getBytes(StandardCharsets.UTF_8),
                signature.trim().toLowerCase(Locale.ROOT).getBytes(StandardCharsets.UTF_8)
        );
    }

    private void ensureConfigured() {
        if (!properties.isConfigured()) {
            throw new BadRequestException(
                    "Cổng thanh toán PayOS chưa được cấu hình (vui lòng bổ sung PAYOS_CLIENT_ID, PAYOS_API_KEY, PAYOS_CHECKSUM_KEY vào .env)"
            );
        }
    }

    private RestClient buildRestClient() {
        return RestClient.builder()
                .baseUrl(properties.getBaseUrl())
                .defaultHeader("x-client-id", properties.getClientId())
                .defaultHeader("x-api-key", properties.getApiKey())
                .build();
    }

    private String sanitizeDescription(String raw) {
        String base = (raw == null || raw.isBlank()) ? "The Sweet Lab" : raw.trim();
        return base.length() <= 25 ? base : base.substring(0, 25);
    }

    private String stringifyWebhookValue(Object value) {
        if (value == null) {
            return "";
        }
        String str = String.valueOf(value);
        if ("null".equalsIgnoreCase(str) || "undefined".equalsIgnoreCase(str)) {
            return "";
        }
        return str;
    }

    private String hmacSha256Hex(String data, String secretKey) {
        try {
            Mac mac = Mac.getInstance("HmacSHA256");
            SecretKeySpec secretKeySpec = new SecretKeySpec(secretKey.getBytes(StandardCharsets.UTF_8), "HmacSHA256");
            mac.init(secretKeySpec);
            byte[] hash = mac.doFinal(data.getBytes(StandardCharsets.UTF_8));
            StringBuilder hex = new StringBuilder(hash.length * 2);
            for (byte b : hash) {
                hex.append(String.format("%02x", b));
            }
            return hex.toString();
        } catch (Exception ex) {
            throw new IllegalStateException("Không thể tạo chữ ký HMAC-SHA256 cho PayOS", ex);
        }
    }

    public record PayOsLinkData(long orderCode, String checkoutUrl, String qrCode, String status) {
    }

    public record PayOsPaymentInfo(long orderCode, String status, long amount) {
    }
}
