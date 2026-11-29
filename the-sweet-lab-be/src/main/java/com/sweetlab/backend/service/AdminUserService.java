package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.AdminUserResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.UserRole;
import org.springframework.data.domain.Pageable;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Định nghĩa nghiệp vụ Admin quản lý tài khoản người dùng (xem danh sách, khóa/mở khóa).
 */
public interface AdminUserService {

    PageResponse<AdminUserResponse> getAllUsers(String keyword, UserRole role, AccountStatus status, Pageable pageable);

    AdminUserResponse updateAccountStatus(Long accountId, AccountStatus newStatus, Long currentAccountId);
}
