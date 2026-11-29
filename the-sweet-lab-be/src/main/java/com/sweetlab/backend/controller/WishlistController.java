package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.ProductSummaryResponse;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.service.WishlistService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.ExceptionHandler;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.ResponseStatus;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;

import java.util.List;

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: API quản lý danh sách yêu thích (/api/v1/wishlist).
 */
@RestController
@RequestMapping("/api/v1/wishlist")
@RequiredArgsConstructor
@Tag(name = "Wishlist", description = "Quản lý sản phẩm yêu thích [Quân]")
public class WishlistController {

    private final WishlistService wishlistService;

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> invalidProductId() {
        return ApiResponse.error(HttpStatus.BAD_REQUEST, "Product ID must be an integer");
    }

    @GetMapping
    @Operation(summary = "Xem danh sách sản phẩm yêu thích")
    public ApiResponse<List<ProductSummaryResponse>> getWishlist(
            @AuthenticationPrincipal CustomUserDetails principal
    ) {
        return ApiResponse.ok(wishlistService.getWishlist(principal.getAccountId()), "Wishlist fetched");
    }

    @PostMapping("/{productId}")
    @Operation(summary = "Lưu sản phẩm vào danh sách yêu thích")
    public ApiResponse<ProductSummaryResponse> addToWishlist(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PathVariable Long productId
    ) {
        return ApiResponse.ok(wishlistService.addToWishlist(principal.getAccountId(), productId), "Product saved to wishlist");
    }

    @DeleteMapping("/{productId}")
    @Operation(summary = "Bỏ lưu sản phẩm khỏi danh sách yêu thích")
    public ApiResponse<Void> removeFromWishlist(
            @AuthenticationPrincipal CustomUserDetails principal,
            @PathVariable Long productId
    ) {
        wishlistService.removeFromWishlist(principal.getAccountId(), productId);
        return ApiResponse.ok(null, "Product removed from wishlist");
    }
}
