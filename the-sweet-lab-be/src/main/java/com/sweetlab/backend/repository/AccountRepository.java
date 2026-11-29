package com.sweetlab.backend.repository;

import com.sweetlab.backend.entity.Account;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.UserRole;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface AccountRepository extends JpaRepository<Account, Long> {
    Optional<Account> findByEmail(String email);
    Optional<Account> findByPhone(String phone);
    boolean existsByEmail(String email);
    boolean existsByPhone(String phone);

    /**
     * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
     * Tìm kiếm và phân trang người dùng theo từ khóa (email, phone, fullName) và bộ lọc role, status.
     */
    @Query(value = """
        SELECT a FROM Account a
        LEFT JOIN a.user u
        WHERE (:keyword IS NULL OR :keyword = ''
               OR LOWER(a.email) LIKE LOWER(CONCAT('%', :keyword, '%'))
               OR a.phone LIKE CONCAT('%', :keyword, '%')
               OR (u.fullName IS NOT NULL AND LOWER(u.fullName) LIKE LOWER(CONCAT('%', :keyword, '%'))))
          AND (:role IS NULL OR a.role = :role)
          AND (:status IS NULL OR a.status = :status)
    """,
    countQuery = """
        SELECT COUNT(a) FROM Account a
        LEFT JOIN a.user u
        WHERE (:keyword IS NULL OR :keyword = ''
               OR LOWER(a.email) LIKE LOWER(CONCAT('%', :keyword, '%'))
               OR a.phone LIKE CONCAT('%', :keyword, '%')
               OR (u.fullName IS NOT NULL AND LOWER(u.fullName) LIKE LOWER(CONCAT('%', :keyword, '%'))))
          AND (:role IS NULL OR a.role = :role)
          AND (:status IS NULL OR a.status = :status)
    """)
    Page<Account> findAllWithFilters(
            @Param("keyword") String keyword,
            @Param("role") UserRole role,
            @Param("status") AccountStatus status,
            Pageable pageable
    );
}
