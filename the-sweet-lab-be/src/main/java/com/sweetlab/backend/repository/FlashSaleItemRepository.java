package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.FlashSaleItem;
import com.sweetlab.backend.entity.FlashSaleItemId;
import com.sweetlab.backend.dto.response.FlashSaleQuote;
import org.springframework.data.jpa.repository.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.Optional;
import java.util.Collection;
import java.util.List;

public interface FlashSaleItemRepository extends JpaRepository<FlashSaleItem, FlashSaleItemId> {
    @Query("""
        select new com.sweetlab.backend.dto.response.FlashSaleQuote(
            s.id, v.id, i.flashSalePrice, least(v.stockQuantity, i.quantityLimit - i.soldQuantity))
        from FlashSaleItem i join i.flashSale s join i.productVariant v
        where v.id in :variantIds and s.status in (UPCOMING, ACTIVE)
          and s.startTime <= :now and :now < s.endTime
          and v.isActive = true and v.product.status = ACTIVE and v.stockQuantity > 0
          and i.flashSalePrice > 0 and i.flashSalePrice < v.price and i.soldQuantity < i.quantityLimit
        """)
    List<FlashSaleQuote> findCartQuotes(Collection<Long> variantIds, LocalDateTime now);

    @Query("""
        select count(i) from FlashSaleItem i join i.flashSale s
        where i.productVariant.id in :ids and (:excludedId is null or s.id <> :excludedId)
          and s.status in (UPCOMING, ACTIVE) and s.startTime < :end and :start < s.endTime
        """)
    long countOverlaps(Collection<Long> ids, Long excludedId, LocalDateTime start, LocalDateTime end);

    // Lock and read current values even if the caller's persistence context contains an older product or sale.
    interface Offer {
        String getStatus();
        LocalDateTime getStartTime();
        LocalDateTime getEndTime();
        BigDecimal getSalePrice();
        BigDecimal getRegularPrice();
        int getRemaining();
        int getVariantActive();
        String getProductStatus();
    }

    @Query(value = """
        select s.status as status, s.start_time as startTime, s.end_time as endTime,
               i.flash_sale_price as salePrice, v.price as regularPrice,
               least(i.quantity_limit - i.sold_quantity, v.stock_quantity) as remaining,
               case when v.is_active then 1 else 0 end as variantActive, p.status as productStatus
        from flash_sales s join flash_sale_items i on i.flash_sale_id = s.id
        join product_variants v on v.id = i.product_variant_id join products p on p.id = v.product_id
        where s.id = :saleId and v.id = :variantId for update
        """, nativeQuery = true)
    Optional<Offer> lockOffer(Long saleId, Long variantId);

    @Modifying
    @Query("""
        update FlashSaleItem i set i.soldQuantity = i.soldQuantity + :quantity
        where i.id.flashSaleId = :saleId and i.id.productVariantId = :variantId
          and i.quantityLimit - i.soldQuantity >= :quantity
        """)
    int claim(Long saleId, Long variantId, int quantity);
}
