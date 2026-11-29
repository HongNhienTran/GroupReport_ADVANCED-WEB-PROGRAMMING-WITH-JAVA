package com.sweetlab.backend.dto.response;

import com.sweetlab.backend.enums.ReviewStatus;
import java.time.LocalDateTime;

public record AdminReviewResponse(Long orderId, Long productId, String orderCode, String productName,
                                  String thumbnailUrl, String customerName, int rating, String comment,
                                  LocalDateTime createdAt, ReviewStatus status) {}
