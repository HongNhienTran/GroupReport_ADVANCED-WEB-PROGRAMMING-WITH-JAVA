package com.sweetlab.backend.dto.response;

import com.sweetlab.backend.enums.OrderStatus;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.Map;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Response DTO cho Báo cáo tổng quan Admin Dashboard.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ReportOverviewResponse {

    private BigDecimal totalRevenue;
    private BigDecimal averageOrderValue;
    private Double revenueGrowthPercent;
    private long totalOrders;
    private long totalUsers;
    private long totalProducts;
    private Map<OrderStatus, Long> ordersByStatus;
    private List<DailyRevenuePoint> revenueTrend;
    private List<TopSellingProductResponse> topSellingProducts;
    private List<TopSellingProductResponse> topRevenueProducts;
    private List<CategoryRevenueResponse> revenueByCategory;

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class DailyRevenuePoint {
        private LocalDate date;
        private BigDecimal revenue;
        private long orderCount;
    }
}
