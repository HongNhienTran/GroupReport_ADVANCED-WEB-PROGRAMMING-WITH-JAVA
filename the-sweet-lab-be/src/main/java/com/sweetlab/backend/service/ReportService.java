package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;

import java.time.LocalDateTime;
import java.util.List;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Định nghĩa nghiệp vụ Báo cáo & Thống kê (doanh thu, đơn hàng, top sản phẩm).
 */
public interface ReportService {

    ReportOverviewResponse getOverviewReport(LocalDateTime fromDate, LocalDateTime toDate);

    List<TopSellingProductResponse> getTopSellingProducts(int limit);
}
