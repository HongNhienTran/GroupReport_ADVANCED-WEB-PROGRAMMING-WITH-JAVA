package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;

/**
 * DTO phản hồi doanh thu theo danh mục sản phẩm.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class CategoryRevenueResponse {

    private Long categoryId;
    private String categoryName;
    private BigDecimal revenue;
    private double percentage;
    private long totalSold;
}
