package com.sweetlab.backend.dto.request;

import com.sweetlab.backend.enums.AccountStatus;
import jakarta.validation.constraints.NotNull;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Request body cho API cập nhật trạng thái người dùng (/api/v1/admin/users/{accountId}/status).
 */
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class UpdateAccountStatusRequest {

    @NotNull(message = "Trạng thái tài khoản không được để trống")
    private AccountStatus status;
}
