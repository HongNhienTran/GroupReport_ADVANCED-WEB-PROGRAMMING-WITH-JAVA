package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.Review;
import com.sweetlab.backend.entity.ReviewId;
import com.sweetlab.backend.entity.Order;
import com.sweetlab.backend.dto.response.ReviewPurchaseResponse;
import com.sweetlab.backend.dto.response.AdminReviewResponse;
import com.sweetlab.backend.dto.response.ReviewStatisticsResponse;
import com.sweetlab.backend.enums.ReviewStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.Modifying;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface ReviewRepository extends JpaRepository<Review, ReviewId> {

    @EntityGraph(attributePaths = "user")
    @Query("select r from Review r where r.product.id = :productId and r.moderationStatus = VISIBLE order by r.createdAt desc")
    List<Review> findByProductIdOrderByCreatedAtDesc(Long productId);

    @Query("""
        select r.id.orderId from Review r where r.product.id = :productId and r.moderationStatus = VISIBLE
          and r.user = r.order.user and r.order.status = DELIVERED
          and exists (select i.id from OrderItem i where i.order = r.order
                      and i.productVariant.product.id = :productId)
        """)
    java.util.Set<Long> findVerifiedOrderIds(Long productId);

    @Query("""
        select new com.sweetlab.backend.dto.response.ReviewPurchaseResponse(
            o.id, o.orderCode, o.status, case when r.id.orderId is null then false else true end)
        from Order o left join Review r on r.order.id = o.id and r.product.id = :productId
        where o.user.account.id = :accountId and exists (
            select i.id from OrderItem i where i.order = o and i.productVariant.product.id = :productId)
        order by o.id desc
        """)
    List<ReviewPurchaseResponse> findPurchases(Long accountId, Long productId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("""
        select o from Order o where o.id = :orderId and o.user.account.id = :accountId
          and o.status = DELIVERED and exists (
              select i.id from OrderItem i where i.order = o and i.productVariant.product.id = :productId)
        """)
    Optional<Order> lockDeliveredPurchase(Long accountId, Long orderId, Long productId);

    @Query("select count(r) from Review r where r.product.id = :productId and r.moderationStatus = VISIBLE")
    long countByProductId(Long productId);

    @Query("select coalesce(avg(r.rating), 0.0) from Review r where r.product.id = :productId and r.moderationStatus = VISIBLE")
    Double findAverageRatingByProductId(@Param("productId") Long productId);

    String ADMIN_ROW = """
        select new com.sweetlab.backend.dto.response.AdminReviewResponse(
            r.id.orderId, r.id.productId, o.orderCode, p.name,
            (select i.imageUrl from ProductImage i where i.product = p
             order by i.isThumbnail desc, i.displayOrder, i.id limit 1),
            u.fullName, r.rating, r.comment, r.createdAt, r.moderationStatus)
        """;
    String ADMIN_FROM = " from Review r join r.product p join r.order o join r.user u ";
    String ADMIN_FILTER = """
        where (:rating is null or r.rating = :rating)
          and (:productId is null or p.id = :productId)
          and (:status is null or r.moderationStatus = :status)
          and (:keyword = '' or locate(lower(:keyword), lower(p.name)) > 0
               or locate(lower(:keyword), lower(u.fullName)) > 0
               or locate(lower(:keyword), lower(o.orderCode)) > 0
               or locate(lower(:keyword), lower(r.comment)) > 0)
        """;

    @Query(value = ADMIN_ROW + ADMIN_FROM + ADMIN_FILTER, countQuery = "select count(r)" + ADMIN_FROM + ADMIN_FILTER)
    Page<AdminReviewResponse> searchAdmin(String keyword, Integer rating, ReviewStatus status, Long productId, Pageable pageable);

    @Query(ADMIN_ROW + ADMIN_FROM + "where r.id = :id")
    Optional<AdminReviewResponse> findAdminDetail(ReviewId id);

    @Query("""
        select new com.sweetlab.backend.dto.response.ReviewStatisticsResponse(
            count(r), coalesce(avg(r.rating), 0.0),
            count(case when r.moderationStatus = VISIBLE then 1 end),
            count(case when r.moderationStatus = HIDDEN then 1 end))
        from Review r
        """)
    ReviewStatisticsResponse statistics();

    @Query("select r.rating, count(r) from Review r group by r.rating")
    List<Object[]> ratingCounts();

    @Query("select r.product.id, r.product.name, avg(r.rating), count(r) from Review r group by r.product.id, r.product.name")
    List<Object[]> productStatistics();

    @Modifying
    @Query("update Review r set r.moderationStatus = :status where r.id = :id")
    void setModerationStatus(ReviewId id, ReviewStatus status);
}
