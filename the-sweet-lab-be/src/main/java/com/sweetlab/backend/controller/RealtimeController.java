package com.sweetlab.backend.controller;

import com.sweetlab.backend.exception.UnauthorizedException;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.service.RealtimeEventService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.MediaType;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "Realtime SSE", description = "Luồng cập nhật đơn hàng theo thời gian thực qua Server-Sent Events")
public class RealtimeController {

    private final RealtimeEventService realtimeEventService;

    @GetMapping(value = "/admin/realtime/orders", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    @Operation(summary = "Kênh SSE nhận cập nhật đơn hàng mới & thay đổi trạng thái cho Admin")
    public SseEmitter streamAdminOrders() {
        return realtimeEventService.subscribeAdmin();
    }

    @GetMapping(value = "/realtime/orders", produces = MediaType.TEXT_EVENT_STREAM_VALUE)
    @Operation(summary = "Kênh SSE nhận cập nhật đơn hàng cá nhân cho khách hàng")
    public SseEmitter streamCustomerOrders(@AuthenticationPrincipal CustomUserDetails userDetails) {
        if (userDetails == null) {
            throw new UnauthorizedException("Vui lòng đăng nhập để nhận cập nhật đơn hàng");
        }
        return realtimeEventService.subscribeCustomer(userDetails.getAccountId());
    }
}
