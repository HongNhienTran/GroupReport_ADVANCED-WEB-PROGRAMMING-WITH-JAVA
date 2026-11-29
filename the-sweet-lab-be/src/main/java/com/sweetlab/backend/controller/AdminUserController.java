package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.UpdateAccountStatusRequest;
import com.sweetlab.backend.dto.response.AdminUserResponse;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.UserRole;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.service.AdminUserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.Parameter;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.web.bind.annotation.*;

import java.util.Set;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: API Admin quản lý tài khoản khách hàng (/api/v1/admin/users).
 */
@RestController
@RequestMapping("/api/v1/admin/users")
@RequiredArgsConstructor
@Tag(name = "Admin User Management", description = "Quản lý danh sách và trạng thái người dùng [Bảo]")
public class AdminUserController {

    private static final Set<String> ALLOWED_SORT_FIELDS = Set.of(
            "id", "email", "phone", "role", "status", "createdAt", "lastLoginAt"
    );

    private final AdminUserService adminUserService;

    @GetMapping
    @Operation(summary = "Lấy danh sách người dùng phân trang kèm bộ lọc [Bảo]")
    public ApiResponse<PageResponse<AdminUserResponse>> getAllUsers(
            @Parameter(description = "Từ khóa tìm kiếm (email, số điện thoại, họ tên)")
            @RequestParam(required = false) String keyword,
            @Parameter(description = "Lọc theo vai trò (CUSTOMER, ADMIN)")
            @RequestParam(required = false) UserRole role,
            @Parameter(description = "Lọc theo trạng thái (ACTIVE, BLOCKED, PENDING_VERIFICATION)")
            @RequestParam(required = false) AccountStatus status,
            @Parameter(description = "Số thứ tự trang (bắt đầu từ 0)")
            @RequestParam(defaultValue = "0") int page,
            @Parameter(description = "Số bản ghi mỗi trang")
            @RequestParam(defaultValue = "10") int size,
            @Parameter(description = "Trường cần sắp xếp (id, email, phone, role, status, createdAt, lastLoginAt)")
            @RequestParam(defaultValue = "createdAt") String sortBy,
            @Parameter(description = "Thứ tự sắp xếp (asc hoặc desc)")
            @RequestParam(defaultValue = "desc") String sortDir
    ) {
        String safeSortBy = ALLOWED_SORT_FIELDS.contains(sortBy) ? sortBy : "createdAt";
        Sort sort = "asc".equalsIgnoreCase(sortDir)
                ? Sort.by(safeSortBy).ascending()
                : Sort.by(safeSortBy).descending();
        Pageable pageable = PageRequest.of(Math.max(0, page), Math.max(1, size), sort);

        PageResponse<AdminUserResponse> response = adminUserService.getAllUsers(keyword, role, status, pageable);
        return ApiResponse.ok(response, "Lấy danh sách người dùng thành công");
    }

    @PutMapping("/{accountId}/status")
    @Operation(summary = "Cập nhật trạng thái tài khoản (khóa/mở khóa) [Bảo]")
    public ApiResponse<AdminUserResponse> updateAccountStatus(
            @Parameter(description = "ID của tài khoản cần cập nhật")
            @PathVariable Long accountId,
            @Valid @RequestBody UpdateAccountStatusRequest request,
            @AuthenticationPrincipal CustomUserDetails currentUser
    ) {
        Long currentAccountId = currentUser != null ? currentUser.getAccountId() : null;
        AdminUserResponse response = adminUserService.updateAccountStatus(accountId, request.getStatus(), currentAccountId);
        return ApiResponse.ok(response, "Cập nhật trạng thái người dùng thành công");
    }
}
