package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.ProductSummaryResponse;

import java.util.List;

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: Định nghĩa nghiệp vụ Danh sách yêu thích (WishItem).
 */
public interface WishlistService {
    List<ProductSummaryResponse> getWishlist(Long accountId);

    ProductSummaryResponse addToWishlist(Long accountId, Long productId);

    void removeFromWishlist(Long accountId, Long productId);
}
