package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.ReviewResponse;
import com.sweetlab.backend.dto.request.ReviewRequest;
import com.sweetlab.backend.dto.response.ReviewPurchaseResponse;
import com.sweetlab.backend.dto.response.AdminReviewResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.dto.response.ReviewStatisticsResponse;
import com.sweetlab.backend.entity.ReviewId;
import com.sweetlab.backend.enums.ReviewStatus;

import java.util.List;

public interface ReviewService {
    List<ReviewResponse> getReviewsByProductId(Long productId);
    List<ReviewPurchaseResponse> getPurchases(Long accountId, Long productId);
    ReviewResponse create(Long accountId, Long productId, ReviewRequest request);
    PageResponse<AdminReviewResponse> searchAdmin(String keyword, Integer rating, ReviewStatus status, String sort, int page, int size);
    PageResponse<AdminReviewResponse> searchAdmin(String keyword, Integer rating, ReviewStatus status, String sort, int page, int size, Long productId);
    java.util.Map<String, Object> analytics();
    ReviewStatisticsResponse statistics();
    AdminReviewResponse getAdminDetail(ReviewId id);
    AdminReviewResponse setStatus(ReviewId id, ReviewStatus status);
}
