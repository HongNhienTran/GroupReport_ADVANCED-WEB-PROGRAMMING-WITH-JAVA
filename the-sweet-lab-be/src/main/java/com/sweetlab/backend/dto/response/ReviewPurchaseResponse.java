package com.sweetlab.backend.dto.response;

import com.sweetlab.backend.enums.OrderStatus;

public record ReviewPurchaseResponse(Long orderId, String orderCode, OrderStatus status, boolean reviewed) {}
