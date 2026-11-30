package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.ReviewRequest;
import com.sweetlab.backend.dto.response.ReviewPurchaseResponse;
import com.sweetlab.backend.dto.response.ReviewResponse;
import com.sweetlab.backend.dto.response.AdminReviewResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.dto.response.ReviewStatisticsResponse;
import com.sweetlab.backend.enums.ReviewStatus;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.Review;
import com.sweetlab.backend.entity.ReviewId;
import com.sweetlab.backend.exception.AppException;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.repository.ReviewRepository;
import com.sweetlab.backend.service.ReviewService;
import jakarta.persistence.EntityManager;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;

import java.nio.charset.StandardCharsets;
import java.util.List;

@Service
@RequiredArgsConstructor
public class ReviewServiceImpl implements ReviewService {

    private final ReviewRepository reviewRepository;
    private final EntityManager entities;

    @Override
    @Transactional(readOnly = true)
    public PageResponse<AdminReviewResponse> searchAdmin(String keyword, Integer rating, ReviewStatus status,
                                                          String sort, int page, int size) {
        return searchAdmin(keyword, rating, status, sort, page, size, null);
    }

    @Override
    @Transactional(readOnly = true)
    public PageResponse<AdminReviewResponse> searchAdmin(String keyword, Integer rating, ReviewStatus status, String sort, int page, int size, Long productId) {
        Sort ordering = switch (sort) {
            case "newest" -> Sort.by(Sort.Order.desc("createdAt"));
            case "oldest" -> Sort.by("createdAt");
            case "rating_desc" -> Sort.by(Sort.Order.desc("rating"), Sort.Order.desc("createdAt"));
            case "rating_asc" -> Sort.by(Sort.Order.asc("rating"), Sort.Order.desc("createdAt"));
            default -> throw new BadRequestException("Thứ tự sắp xếp không hợp lệ");
        };
        if ((long) page * size > Integer.MAX_VALUE) throw new BadRequestException("Số trang quá lớn");
        var pageable = PageRequest.of(page, size, ordering.and(Sort.by("id.orderId", "id.productId")));
        return PageResponse.from(reviewRepository.searchAdmin(keyword.strip(), rating, status, productId, pageable));
    }

    @Override
    @Transactional(readOnly = true)
    public java.util.Map<String, Object> analytics() {
        long[] counts = new long[5];
        for (Object[] row : reviewRepository.ratingCounts()) counts[((Number) row[0]).intValue() - 1] = ((Number) row[1]).longValue();
        var products = reviewRepository.productStatistics().stream().map(row -> java.util.Map.of("productId", row[0], "name", row[1], "average", row[2], "count", row[3])).toList();
        return java.util.Map.of("counts", counts, "products", products);
    }

    @Override
    @Transactional(readOnly = true)
    public ReviewStatisticsResponse statistics() {
        return reviewRepository.statistics();
    }

    @Override
    @Transactional(readOnly = true)
    public AdminReviewResponse getAdminDetail(ReviewId id) {
        return reviewRepository.findAdminDetail(id)
                .orElseThrow(() -> new AppException(HttpStatus.NOT_FOUND, "Không tìm thấy đánh giá"));
    }

    @Override
    @Transactional
    public AdminReviewResponse setStatus(ReviewId id, ReviewStatus status) {
        reviewRepository.setModerationStatus(id, status);
        return getAdminDetail(id);
    }

    @Override
    @Transactional(readOnly = true)
    public List<ReviewResponse> getReviewsByProductId(Long productId) {
        var verified = reviewRepository.findVerifiedOrderIds(productId);
        return reviewRepository.findByProductIdOrderByCreatedAtDesc(productId).stream()
                .map(review -> toResponse(review, verified.contains(review.getId().getOrderId()))).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public List<ReviewPurchaseResponse> getPurchases(Long accountId, Long productId) {
        return reviewRepository.findPurchases(accountId, productId);
    }

    @Override
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public ReviewResponse create(Long accountId, Long productId, ReviewRequest request) {
        String comment = checkedComment(request);
        var order = reviewRepository.lockDeliveredPurchase(accountId, request.orderId(), productId).orElseThrow(this::ineligible);
        var id = new ReviewId(order.getId(), productId);
        if (reviewRepository.existsById(id)) throw duplicate();
        var review = Review.builder().id(id).order(order).product(entities.getReference(Product.class, productId))
                .user(order.getUser()).rating(request.rating().intValueExact()).comment(comment.isEmpty() ? null : comment).build();
        entities.persist(review);
        entities.flush();
        return toResponse(review, true);
    }

    private String checkedComment(ReviewRequest request) {
        String comment = request.comment() == null ? "" : request.comment().strip();
        // MariaDB TEXT stores at most 65,535 bytes, including multibyte Vietnamese text.
        if (comment.getBytes(StandardCharsets.UTF_8).length > 65_535)
            throw new BadRequestException("Nhận xét vượt quá giới hạn lưu trữ 65.535 byte");
        return comment;
    }

    private AppException ineligible() {
        return new AppException(HttpStatus.FORBIDDEN, "Bạn chỉ có thể đánh giá sản phẩm trong đơn đã giao của mình");
    }

    private AppException duplicate() {
        return new AppException(HttpStatus.CONFLICT, "Bạn đã đánh giá sản phẩm này trong đơn hàng đã chọn");
    }

    private ReviewResponse toResponse(Review r, boolean verified) {
        return ReviewResponse.builder()
                        .orderId(r.getId().getOrderId())
                        .productId(r.getId().getProductId())
                        .userId(r.getUser().getId())
                        .userFullName(r.getUser().getFullName())
                        .userAvatarUrl(r.getUser().getAvatarUrl())
                        .rating(r.getRating())
                        .comment(r.getComment())
                        .createdAt(r.getCreatedAt())
                        .verifiedPurchase(verified)
                        .build();
    }
}
