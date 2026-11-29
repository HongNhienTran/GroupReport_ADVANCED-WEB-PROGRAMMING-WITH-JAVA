package com.sweetlab.backend.dto.response;

import com.sweetlab.backend.entity.Account;
import com.sweetlab.backend.entity.User;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.Gender;
import com.sweetlab.backend.enums.UserRole;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDate;
import java.time.LocalDateTime;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Response DTO cho màn hình Quản lý người dùng phía Admin.
 */
@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AdminUserResponse {

    private Long accountId;
    private Long userId;
    private String email;
    private String phone;
    private String fullName;
    private String avatarUrl;
    private LocalDate dateOfBirth;
    private Gender gender;
    private UserRole role;
    private AccountStatus status;
    private LocalDateTime createdAt;
    private LocalDateTime lastLoginAt;

    public static AdminUserResponse fromAccount(Account account) {
        if (account == null) {
            return null;
        }
        User user = account.getUser();
        return AdminUserResponse.builder()
                .accountId(account.getId())
                .userId(user != null ? user.getId() : null)
                .email(account.getEmail())
                .phone(account.getPhone())
                .fullName(user != null ? user.getFullName() : null)
                .avatarUrl(user != null ? user.getAvatarUrl() : null)
                .dateOfBirth(user != null ? user.getDateOfBirth() : null)
                .gender(user != null ? user.getGender() : null)
                .role(account.getRole())
                .status(account.getStatus())
                .createdAt(account.getCreatedAt())
                .lastLoginAt(account.getLastLoginAt())
                .build();
    }
}
