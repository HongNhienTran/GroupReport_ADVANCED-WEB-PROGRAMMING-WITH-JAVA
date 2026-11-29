package com.sweetlab.backend.dto.response;

import com.sweetlab.backend.enums.FlashSaleStatus;
import java.math.BigDecimal;
import java.time.Instant;
import java.time.LocalDateTime;
import java.util.List;

public record FlashSaleResponse(Long id, String title, LocalDateTime startTime, LocalDateTime endTime,
                                Instant endsAt, FlashSaleStatus status, List<Item> items) {
    public record Item(Long productId, String productName, String slug, String thumbnailUrl,
                       Long variantId, String variantName, String sku, BigDecimal regularPrice,
                       BigDecimal flashSalePrice, int quantityLimit, int soldQuantity, int remaining) {}
}
