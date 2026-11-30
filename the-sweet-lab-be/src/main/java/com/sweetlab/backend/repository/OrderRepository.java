package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<Order, Long> {
    Optional<Order> findByOrderCode(String orderCode);
    List<Order> findByUserIdOrderByCreatedAtDesc(Long userId);

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Tính tổng doanh thu thực tế từ các đơn hàng thanh toán thành công (không bị hủy).
     */
    @Query("""
        SELECT COALESCE(SUM(p.amount), 0)
        FROM Payment p
        JOIN p.order o
        WHERE p.status = com.sweetlab.backend.enums.PaymentStatus.SUCCESS
          AND o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
    """)
    BigDecimal calculateTotalRevenue(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate
    );

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Đếm số lượng đơn hàng có thanh toán thành công (không bị hủy).
     */
    @Query("""
        SELECT COUNT(DISTINCT o.id)
        FROM Payment p
        JOIN p.order o
        WHERE p.status = com.sweetlab.backend.enums.PaymentStatus.SUCCESS
          AND o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
    """)
    long countCompletedOrders(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate
    );

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Đếm số lượng đơn hàng theo từng trạng thái (OrderStatus).
     */
    @Query("""
        SELECT o.status, COUNT(o)
        FROM Order o
        GROUP BY o.status
    """)
    List<Object[]> countOrdersByStatus();

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Thống kê xu hướng doanh thu và số đơn theo từng ngày từ startDate đến nay.
     */
    @Query("""
        SELECT cast(o.createdAt as LocalDate),
               COALESCE(SUM(p.amount), 0),
               COUNT(o)
        FROM Payment p
        JOIN p.order o
        WHERE p.status = com.sweetlab.backend.enums.PaymentStatus.SUCCESS
          AND o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND o.createdAt >= :startDate
        GROUP BY cast(o.createdAt as LocalDate)
        ORDER BY cast(o.createdAt as LocalDate) ASC
    """)
    List<Object[]> getDailyRevenueTrend(@Param("startDate") LocalDateTime startDate);
}
