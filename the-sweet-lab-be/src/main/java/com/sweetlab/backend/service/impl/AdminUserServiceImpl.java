package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.response.AdminUserResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.entity.Account;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.UserRole;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.repository.AccountRepository;
import com.sweetlab.backend.repository.UserRepository;
import com.sweetlab.backend.service.AdminUserService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Triển khai quản lý người dùng từ AccountRepository & UserRepository.
 */
@Service
@RequiredArgsConstructor
public class AdminUserServiceImpl implements AdminUserService {

    private final AccountRepository accountRepository;
    private final UserRepository userRepository;

    @Override
    @Transactional(readOnly = true)
    public PageResponse<AdminUserResponse> getAllUsers(String keyword, UserRole role, AccountStatus status, Pageable pageable) {
        String trimmedKeyword = (keyword != null && !keyword.trim().isEmpty()) ? keyword.trim() : null;
        Page<Account> pageData = accountRepository.findAllWithFilters(trimmedKeyword, role, status, pageable);
        Page<AdminUserResponse> mapped = pageData.map(AdminUserResponse::fromAccount);
        return PageResponse.from(mapped);
    }

    @Override
    @Transactional
    public AdminUserResponse updateAccountStatus(Long accountId, AccountStatus newStatus, Long currentAccountId) {
        Account account = accountRepository.findById(accountId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy tài khoản với ID: " + accountId));

        if (newStatus == AccountStatus.BLOCKED) {
            // Không được tự khóa tài khoản của chính mình
            if (accountId.equals(currentAccountId)) {
                throw new BadRequestException("Không thể tự khóa tài khoản của chính mình");
            }
            // Không được phép khóa bất kỳ tài khoản nào có role ADMIN
            if (account.getRole() == UserRole.ADMIN) {
                throw new BadRequestException("Không thể khóa tài khoản có vai trò Quản trị viên (ADMIN)");
            }
        }

        account.setStatus(newStatus);
        Account saved = accountRepository.save(account);
        return AdminUserResponse.fromAccount(saved);
    }
}
