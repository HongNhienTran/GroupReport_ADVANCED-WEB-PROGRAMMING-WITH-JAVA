package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.util.List;

/**
 * DTO phản hồi phân tích chi tiết một nhãn hàng kèm danh sách sản phẩm thuộc nhãn hàng đó.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class BrandDetailAnalyticsResponse {

    private Long id;
    private String name;
    private String slug;
    private String logoUrl;
    private String country;
    private int totalProducts;
    private int totalStock;
    private long totalSold;
    private BigDecimal totalRevenue;
    private double revenueSharePercent;
    private List<ProductPerformanceResponse> products;
}
