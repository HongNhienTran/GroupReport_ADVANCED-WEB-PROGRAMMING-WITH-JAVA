package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.OrderItem;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;

public interface OrderItemRepository extends JpaRepository<OrderItem, Long> {

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Tổng hợp top sản phẩm bán chạy nhất dựa trên số lượng đã bán của các đơn không bị hủy.
     */
    @Query("""
        SELECT i.productVariant.product.id,
               i.productVariant.product.name,
               i.productVariant.product.slug,
               i.productVariant.product.category.name,
               COALESCE(SUM(i.quantity), 0),
               COALESCE(SUM(i.unitPrice * i.quantity), 0)
        FROM OrderItem i
        JOIN i.order o
        WHERE o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
        GROUP BY i.productVariant.product.id,
                 i.productVariant.product.name,
                 i.productVariant.product.slug,
                 i.productVariant.product.category.name
        ORDER BY SUM(i.quantity) DESC
    """)
    List<Object[]> findTopSellingProducts(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate,
            Pageable pageable
    );

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Tổng hợp top sản phẩm có doanh thu cao nhất.
     */
    @Query("""
        SELECT i.productVariant.product.id,
               i.productVariant.product.name,
               i.productVariant.product.slug,
               i.productVariant.product.category.name,
               COALESCE(SUM(i.quantity), 0),
               COALESCE(SUM(i.unitPrice * i.quantity), 0)
        FROM OrderItem i
        JOIN i.order o
        WHERE o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
        GROUP BY i.productVariant.product.id,
                 i.productVariant.product.name,
                 i.productVariant.product.slug,
                 i.productVariant.product.category.name
        ORDER BY SUM(i.unitPrice * i.quantity) DESC
    """)
    List<Object[]> findTopRevenueProducts(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate,
            Pageable pageable
    );

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Doanh thu và số lượng bán gom nhóm theo Danh mục sản phẩm.
     */
    @Query("""
        SELECT c.id,
               c.name,
               COALESCE(SUM(i.unitPrice * i.quantity), 0),
               COALESCE(SUM(i.quantity), 0)
        FROM OrderItem i
        JOIN i.order o
        JOIN i.productVariant.product.category c
        WHERE o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
        GROUP BY c.id, c.name
        ORDER BY SUM(i.unitPrice * i.quantity) DESC
    """)
    List<Object[]> findRevenueByCategory(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate
    );

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Doanh thu và số lượng bán gom nhóm theo Nhãn hàng (Brand).
     */
    @Query("""
        SELECT b.id,
               COALESCE(SUM(i.quantity), 0),
               COALESCE(SUM(i.unitPrice * i.quantity), 0)
        FROM OrderItem i
        JOIN i.order o
        JOIN i.productVariant.product.brand b
        WHERE o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
        GROUP BY b.id
    """)
    List<Object[]> findSalesByBrand(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate
    );

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Thống kê bán hàng của từng sản phẩm trong khoảng thời gian.
     */
    @Query("""
        SELECT i.productVariant.product.id,
               COALESCE(SUM(i.quantity), 0),
               COALESCE(SUM(i.unitPrice * i.quantity), 0)
        FROM OrderItem i
        JOIN i.order o
        WHERE o.status != com.sweetlab.backend.enums.OrderStatus.CANCELLED
          AND (:startDate IS NULL OR o.createdAt >= :startDate)
          AND (:endDate IS NULL OR o.createdAt <= :endDate)
        GROUP BY i.productVariant.product.id
    """)
    List<Object[]> findProductSalesSummaries(
            @Param("startDate") LocalDateTime startDate,
            @Param("endDate") LocalDateTime endDate
    );
}
