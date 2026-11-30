package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * DTO phản hồi hiệu suất kinh doanh của Nhãn hàng (Brand Analytics).
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BrandPerformanceResponse {

    private Long id;
    private String name;
    private String slug;
    private String logoUrl;
    private String country;
    private int totalProducts;
    private int activeProducts;
    private int inactiveProducts;
    private int totalStock;
    private long totalSold;
    private BigDecimal totalRevenue;
    private double revenueSharePercent;
}
