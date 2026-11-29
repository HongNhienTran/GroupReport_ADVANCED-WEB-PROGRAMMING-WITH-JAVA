package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.FlashSale;
import com.sweetlab.backend.entity.ProductVariant;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.*;
import java.time.LocalDateTime;
import java.util.Collection;
import java.util.List;
import java.util.Optional;

public interface FlashSaleRepository extends JpaRepository<FlashSale, Long> {
    @Query("""
        select s from FlashSale s where s.status in (UPCOMING, ACTIVE)
          and s.startTime <= :now and s.endTime > :now order by s.endTime, s.id
        """)
    List<FlashSale> findActive(LocalDateTime now);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select s from FlashSale s where s.id = :id")
    Optional<FlashSale> lockSale(Long id);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select v from ProductVariant v where v.id in :ids order by v.id")
    List<ProductVariant> lockVariants(Collection<Long> ids);
}
