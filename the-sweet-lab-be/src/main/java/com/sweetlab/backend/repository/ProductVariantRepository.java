package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.ProductVariant;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;
import java.util.Optional;

public interface ProductVariantRepository extends JpaRepository<ProductVariant, Long> {
    Optional<ProductVariant> findBySku(String sku);
    List<ProductVariant> findByProductId(Long productId);

    @Query("""
        SELECT v.product.id, COUNT(v), COALESCE(SUM(v.stockQuantity), 0)
        FROM ProductVariant v
        GROUP BY v.product.id
    """)
    List<Object[]> countAndStockByProductId();
}
