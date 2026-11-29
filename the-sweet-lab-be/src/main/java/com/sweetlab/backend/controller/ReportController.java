package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;
import com.sweetlab.backend.service.ReportService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.time.LocalDateTime;
import java.util.List;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: API thống kê cho Admin (/api/v1/admin/reports).
 */
@RestController
@RequestMapping("/api/v1/admin/reports")
@RequiredArgsConstructor
@Tag(name = "Admin Report", description = "Báo cáo doanh thu và thống kê hệ thống [Bảo]")
public class ReportController {

    private final ReportService reportService;

    @GetMapping("/overview")
    @Operation(summary = "Lấy báo cáo tổng quan (doanh thu, đơn hàng, người dùng, xu hướng ngày, top sản phẩm) [Bảo]")
    public ApiResponse<ReportOverviewResponse> getOverviewReport(
            @Parameter(description = "Từ ngày (ISO format: YYYY-MM-DDTHH:mm:ss)")
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime fromDate,
            @Parameter(description = "Đến ngày (ISO format: YYYY-MM-DDTHH:mm:ss)")
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime toDate
    ) {
        ReportOverviewResponse report = reportService.getOverviewReport(fromDate, toDate);
        return ApiResponse.ok(report, "Lấy báo cáo tổng quan thành công");
    }

    @GetMapping("/top-products")
    @Operation(summary = "Lấy danh sách top sản phẩm bán chạy nhất [Bảo]")
    public ApiResponse<List<TopSellingProductResponse>> getTopSellingProducts(
            @Parameter(description = "Số lượng sản phẩm cần lấy (mặc định 5)")
            @RequestParam(defaultValue = "5") int limit
    ) {
        List<TopSellingProductResponse> topProducts = reportService.getTopSellingProducts(limit);
        return ApiResponse.ok(topProducts, "Lấy danh sách top sản phẩm bán chạy thành công");
    }
}
