package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.ReviewStatusRequest;
import com.sweetlab.backend.dto.response.AdminReviewResponse;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.dto.response.ReviewStatisticsResponse;
import com.sweetlab.backend.entity.ReviewId;
import com.sweetlab.backend.enums.ReviewStatus;
import com.sweetlab.backend.service.ReviewService;
import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.Positive;
import jakarta.validation.constraints.Size;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.validation.annotation.Validated;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

@RestController
@RequestMapping("/api/v1/admin/reviews")
@RequiredArgsConstructor
@Validated
@PreAuthorize("hasRole('ADMIN')")
public class AdminReviewController {
    private final ReviewService reviews;

    @GetMapping
    public ApiResponse<PageResponse<AdminReviewResponse>> list(
            @RequestParam(defaultValue = "") @Size(max = 255) String keyword,
            @RequestParam(required = false) @Min(1) @Max(5) Integer rating,
            @RequestParam(required = false) ReviewStatus status,
            @RequestParam(required = false) @Positive Long productId,
            @RequestParam(defaultValue = "newest") String sort,
            @RequestParam(defaultValue = "0") @Min(0) int page,
            @RequestParam(defaultValue = "20") @Min(1) @Max(100) int size) {
        return ApiResponse.ok(reviews.searchAdmin(keyword, rating, status, sort, page, size, productId), "Danh sách đánh giá");
    }

    @GetMapping("/analytics")
    public ApiResponse<java.util.Map<String, Object>> analytics() {
        return ApiResponse.ok(reviews.analytics(), "Phân tích đánh giá");
    }

    @GetMapping("/statistics")
    public ApiResponse<ReviewStatisticsResponse> statistics() {
        return ApiResponse.ok(reviews.statistics(), "Thống kê đánh giá");
    }

    @GetMapping("/{orderId}/{productId}")
    public ApiResponse<AdminReviewResponse> detail(@PathVariable @Positive Long orderId,
                                                 @PathVariable @Positive Long productId) {
        return ApiResponse.ok(reviews.getAdminDetail(new ReviewId(orderId, productId)), "Chi tiết đánh giá");
    }

    @PatchMapping("/{orderId}/{productId}/status")
    public ApiResponse<AdminReviewResponse> setStatus(@PathVariable @Positive Long orderId,
            @PathVariable @Positive Long productId, @Valid @RequestBody ReviewStatusRequest request) {
        var status = ReviewStatus.valueOf(request.status());
        var review = reviews.setStatus(new ReviewId(orderId, productId), status);
        return ApiResponse.ok(review, status == ReviewStatus.HIDDEN ? "Đã ẩn đánh giá" : "Đã khôi phục đánh giá");
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> invalidParameter(MethodArgumentTypeMismatchException ex) {
        return ApiResponse.error(HttpStatus.BAD_REQUEST, "Giá trị không hợp lệ cho tham số " + ex.getName());
    }
}
