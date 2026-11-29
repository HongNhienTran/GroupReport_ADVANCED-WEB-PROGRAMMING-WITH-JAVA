package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.ReviewRequest;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.ReviewPurchaseResponse;
import com.sweetlab.backend.dto.response.ReviewResponse;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.service.ReviewService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.prepost.PreAuthorize;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "Product Review", description = "Xem đánh giá và bình luận của khách hàng theo sản phẩm")
public class ReviewController {

    private static final String PRODUCT_REVIEWS = "/products/{productId}/reviews";
    private final ReviewService reviewService;

    @GetMapping(PRODUCT_REVIEWS)
    @Operation(summary = "Lấy danh sách đánh giá & bình luận của sản phẩm")
    public ResponseEntity<ApiResponse<List<ReviewResponse>>> getProductReviews(@PathVariable Long productId) {
        return ResponseEntity.ok(ApiResponse.ok(reviewService.getReviewsByProductId(productId), "Reviews fetched"));
    }

    @GetMapping("/reviews/purchases")
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Các đơn của khách hàng có chứa sản phẩm và trạng thái đánh giá")
    public ApiResponse<List<ReviewPurchaseResponse>> purchases(@AuthenticationPrincipal CustomUserDetails user,
                                                               @RequestParam Long productId) {
        return ApiResponse.ok(reviewService.getPurchases(user.getAccountId(), productId), "Đã kiểm tra điều kiện đánh giá");
    }

    @PostMapping(value = PRODUCT_REVIEWS, consumes = MediaType.APPLICATION_JSON_VALUE)
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(summary = "Đánh giá sản phẩm trong đơn hàng đã giao")
    public ResponseEntity<ApiResponse<ReviewResponse>> create(@AuthenticationPrincipal CustomUserDetails user,
            @PathVariable Long productId, @Valid @RequestBody ReviewRequest request) {
        return ResponseEntity.status(HttpStatus.CREATED).body(ApiResponse.created(
                reviewService.create(user.getAccountId(), productId, request), "Đã gửi đánh giá"));
    }

    @PostMapping(value = PRODUCT_REVIEWS, consumes = "!" + MediaType.APPLICATION_JSON_VALUE)
    @PreAuthorize("hasRole('CUSTOMER')")
    @Operation(hidden = true)
    public ResponseEntity<ApiResponse<Void>> rejectUnsupportedContentType() {
        var status = HttpStatus.UNSUPPORTED_MEDIA_TYPE;
        return ResponseEntity.status(status).body(ApiResponse.error(status, "Vui lòng gửi đánh giá dưới dạng JSON."));
    }
}
