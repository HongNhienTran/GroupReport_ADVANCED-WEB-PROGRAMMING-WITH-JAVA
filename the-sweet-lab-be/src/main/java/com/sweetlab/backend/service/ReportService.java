package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.dto.response.ProductPerformanceResponse;
import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;
import org.springframework.data.domain.Pageable;

import java.time.LocalDateTime;
import java.util.List;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Định nghĩa nghiệp vụ Báo cáo & Thống kê (doanh thu, đơn hàng, top sản phẩm, phân tích hiệu suất).
 */
public interface ReportService {

    ReportOverviewResponse getOverviewReport(LocalDateTime fromDate, LocalDateTime toDate);

    List<TopSellingProductResponse> getTopSellingProducts(int limit);

    PageResponse<ProductPerformanceResponse> getProductsPerformance(
            LocalDateTime fromDate,
            LocalDateTime toDate,
            String keyword,
            Long categoryId,
            String sortBy,
            String sortDir,
            Pageable pageable
    );
}
