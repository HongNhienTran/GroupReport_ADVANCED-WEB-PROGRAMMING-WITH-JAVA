package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.dto.response.ProductPerformanceResponse;
import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;
import com.sweetlab.backend.service.ReportService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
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

    @GetMapping("/products-performance")
    @Operation(summary = "Lấy bảng xếp hạng và phân tích hiệu suất sản phẩm phân trang [Bảo]")
    public ApiResponse<PageResponse<ProductPerformanceResponse>> getProductsPerformance(
            @Parameter(description = "Từ ngày (ISO format: YYYY-MM-DDTHH:mm:ss)")
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime fromDate,
            @Parameter(description = "Đến ngày (ISO format: YYYY-MM-DDTHH:mm:ss)")
            @RequestParam(required = false) @DateTimeFormat(iso = DateTimeFormat.ISO.DATE_TIME) LocalDateTime toDate,
            @Parameter(description = "Từ khóa tìm kiếm theo tên hoặc SKU")
            @RequestParam(required = false) String keyword,
            @Parameter(description = "Lọc theo danh mục ID")
            @RequestParam(required = false) Long categoryId,
            @Parameter(description = "Sắp xếp theo: revenue (Doanh thu), sold (Số lượng), views (Lượt xem), stock (Tồn kho), conversion (Tỷ lệ chuyển đổi)")
            @RequestParam(defaultValue = "revenue") String sortBy,
            @Parameter(description = "Thứ tự sắp xếp: desc hoặc asc")
            @RequestParam(defaultValue = "desc") String sortDir,
            @Parameter(description = "Số trang (bắt đầu từ 0)")
            @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Số lượng mục trên mỗi trang")
            @RequestParam(defaultValue = "10") int size
    ) {
        Pageable pageable = PageRequest.of(Math.max(0, page), Math.max(1, size));
        PageResponse<ProductPerformanceResponse> performance = reportService.getProductsPerformance(
                fromDate, toDate, keyword, categoryId, sortBy, sortDir, pageable
        );
        return ApiResponse.ok(performance, "Lấy dữ liệu hiệu suất sản phẩm thành công");
    }
}
