package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.OrderItem;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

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
        GROUP BY i.productVariant.product.id,
                 i.productVariant.product.name,
                 i.productVariant.product.slug,
                 i.productVariant.product.category.name
        ORDER BY SUM(i.quantity) DESC
    """)
    List<Object[]> findTopSellingProducts(Pageable pageable);
}
