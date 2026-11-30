package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.PayOsWebhookRequest;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.PayOsPaymentLinkResponse;
import com.sweetlab.backend.dto.response.PaymentResponse;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.service.PaymentService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Map;

/**
 * [PHÂN CÔNG: QUANG - Nhánh feat/quang-order-payment-shipment]
 * Nhiệm vụ: API cổng thanh toán PayOS (tạo link QR, xác thực return URL và nhận webhook).
 */
@RestController
@RequestMapping("/api/v1/payments")
@RequiredArgsConstructor
@Tag(name = "Payment (PayOS)", description = "Tạo link thanh toán VietQR PayOS, xác thực giao dịch và Webhook [Quang]")
public class PaymentController {

    private final PaymentService paymentService;

    @PostMapping("/payos/create/{orderId}")
    @Operation(summary = "Tạo (hoặc tạo lại) link thanh toán VietQR PayOS cho đơn BANKING đang chờ thanh toán")
    public ResponseEntity<ApiResponse<PayOsPaymentLinkResponse>> createPayOsPaymentLink(
            @AuthenticationPrincipal CustomUserDetails userDetails,
            @PathVariable Long orderId
    ) {
        Long accountId = userDetails != null ? userDetails.getAccountId() : null;
        PayOsPaymentLinkResponse link = paymentService.createPayOsPaymentLink(accountId, orderId);
        return ResponseEntity.ok(ApiResponse.ok(link, "Tạo link thanh toán PayOS thành công"));
    }

    @PostMapping("/payos/verify/{payosOrderCode}")
    @Operation(summary = "Xác thực trạng thái giao dịch PayOS trực tiếp từ server PayOS (Return URL)")
    public ResponseEntity<ApiResponse<PaymentResponse>> verifyPayOsPayment(
            @AuthenticationPrincipal CustomUserDetails userDetails,
            @PathVariable Long payosOrderCode
    ) {
        Long accountId = userDetails != null ? userDetails.getAccountId() : null;
        PaymentResponse payment = paymentService.verifyPayOsPayment(accountId, payosOrderCode);
        return ResponseEntity.ok(ApiResponse.ok(payment, "Đã kiểm tra trạng thái thanh toán PayOS"));
    }

    @PostMapping("/payos/webhook")
    @Operation(summary = "Webhook nhận thông báo thanh toán tự động từ server PayOS (HMAC-SHA256)")
    public ResponseEntity<Map<String, Object>> handlePayOsWebhook(
            @RequestBody(required = false) PayOsWebhookRequest webhook
    ) {
        paymentService.handlePayOsWebhook(webhook);
        return ResponseEntity.ok(Map.of("success", true));
    }
}
