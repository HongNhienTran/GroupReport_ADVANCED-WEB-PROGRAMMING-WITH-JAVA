package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.WishItem;
import com.sweetlab.backend.entity.WishItemId;
import com.sweetlab.backend.entity.User;
import jakarta.persistence.LockModeType;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Lock;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface WishItemRepository extends JpaRepository<WishItem, WishItemId> {
    @EntityGraph(attributePaths = {"product.category", "product.brand"})
    List<WishItem> findByUserIdOrderByAddedAtDescIdProductIdDesc(Long userId);

    @Lock(LockModeType.PESSIMISTIC_WRITE)
    @Query("select u from User u where u.account.id = :accountId")
    Optional<User> lockOwnerByAccountId(@Param("accountId") Long accountId);
}
