package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Response DTO cho top sản phẩm bán chạy nhất.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class TopSellingProductResponse {

    private Long productId;
    private String name;
    private String slug;
    private String categoryName;
    private String thumbnailUrl;
    private long totalSold;
    private BigDecimal totalRevenue;
}
