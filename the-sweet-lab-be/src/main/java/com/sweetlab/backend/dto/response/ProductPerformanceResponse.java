package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * DTO phản hồi hiệu suất và bảng xếp hạng chi tiết sản phẩm.
 */
@Getter
@Builder(toBuilder = true)
@NoArgsConstructor
@AllArgsConstructor
public class ProductPerformanceResponse {

    private Long productId;
    private String name;
    private String slug;
    private String categoryName;
    private String thumbnailUrl;
    private int variantCount;
    private int totalStock;
    private long totalSold;
    private BigDecimal totalRevenue;
    private double revenueSharePercent;
    private long viewCount;
    private double conversionRate;
}
