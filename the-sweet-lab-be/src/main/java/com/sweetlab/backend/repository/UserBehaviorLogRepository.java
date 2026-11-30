package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.UserBehaviorLog;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface UserBehaviorLogRepository extends JpaRepository<UserBehaviorLog, Long> {

    List<UserBehaviorLog> findByUserIdOrderByCreatedAtDesc(Long userId, Pageable pageable);

    List<UserBehaviorLog> findByGuestSessionIdOrderByCreatedAtDesc(String guestSessionId, Pageable pageable);

    @Query("""
            SELECT l.product.id
            FROM UserBehaviorLog l
            WHERE l.product IS NOT NULL
            GROUP BY l.product.id
            ORDER BY SUM(l.weight) DESC
            """)
    List<Long> findTopInteractedProductIds(Pageable pageable);

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Thống kê số lượt xem sản phẩm (actionType = VIEW) theo từng sản phẩm.
     */
    @Query("""
            SELECT l.product.id, COUNT(l)
            FROM UserBehaviorLog l
            WHERE l.product IS NOT NULL
              AND l.actionType = com.sweetlab.backend.enums.BehaviorActionType.VIEW
              AND (:startDate IS NULL OR l.createdAt >= :startDate)
              AND (:endDate IS NULL OR l.createdAt <= :endDate)
            GROUP BY l.product.id
            """)
    List<Object[]> countViewsByProduct(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate
    );
}
