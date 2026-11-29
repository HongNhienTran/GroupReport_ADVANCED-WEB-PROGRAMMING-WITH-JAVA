package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.AdminUserResponse;
import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.entity.Account;
import com.sweetlab.backend.entity.User;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.UserRole;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.repository.AccountRepository;
import com.sweetlab.backend.repository.UserRepository;
import com.sweetlab.backend.service.impl.AdminUserServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;

import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Unit Tests cho AdminUserServiceImpl (phân trang/lọc user, khóa/mở khóa và bảo vệ tài khoản ADMIN).
 */
@ExtendWith(MockitoExtension.class)
class AdminUserServiceTest {

    @Mock
    private AccountRepository accountRepository;
    @Mock
    private UserRepository userRepository;

    @InjectMocks
    private AdminUserServiceImpl adminUserService;

    private Account adminAccount;
    private Account otherAdminAccount;
    private Account customerAccount;

    @BeforeEach
    void setUp() {
        adminAccount = Account.builder()
                .id(1L)
                .email("admin@thesweetlab.vn")
                .role(UserRole.ADMIN)
                .status(AccountStatus.ACTIVE)
                .build();

        otherAdminAccount = Account.builder()
                .id(99L)
                .email("admin2@thesweetlab.vn")
                .role(UserRole.ADMIN)
                .status(AccountStatus.ACTIVE)
                .build();

        customerAccount = Account.builder()
                .id(2L)
                .email("minhanh.nguyen@gmail.com")
                .phone("0902000002")
                .role(UserRole.CUSTOMER)
                .status(AccountStatus.ACTIVE)
                .user(User.builder().id(2L).fullName("Nguyễn Minh Anh").build())
                .build();
    }

    @Test
    @DisplayName("getAllUsers() - Chuẩn hóa keyword và trả về danh sách phân trang")
    void getAllUsers_trimsKeywordAndReturnsPage() {
        Pageable pageable = PageRequest.of(0, 10);
        when(accountRepository.findAllWithFilters("Minh Anh", UserRole.CUSTOMER, AccountStatus.ACTIVE, pageable))
                .thenReturn(new PageImpl<>(List.of(customerAccount), pageable, 1));

        PageResponse<AdminUserResponse> result = adminUserService.getAllUsers(
                "  Minh Anh  ", UserRole.CUSTOMER, AccountStatus.ACTIVE, pageable
        );

        assertThat(result.getTotalElements()).isEqualTo(1);
        assertThat(result.getContent().get(0).getFullName()).isEqualTo("Nguyễn Minh Anh");
    }

    @Test
    @DisplayName("updateAccountStatus() - Khóa và mở khóa tài khoản CUSTOMER thành công")
    void updateAccountStatus_blockAndUnblockCustomer_success() {
        when(accountRepository.findById(2L)).thenReturn(Optional.of(customerAccount));
        when(accountRepository.save(any(Account.class))).thenAnswer(inv -> inv.getArgument(0));

        AdminUserResponse blocked = adminUserService.updateAccountStatus(2L, AccountStatus.BLOCKED, 1L);
        assertThat(blocked.getStatus()).isEqualTo(AccountStatus.BLOCKED);

        AdminUserResponse active = adminUserService.updateAccountStatus(2L, AccountStatus.ACTIVE, 1L);
        assertThat(active.getStatus()).isEqualTo(AccountStatus.ACTIVE);
    }

    @Test
    @DisplayName("updateAccountStatus() - Chặn Admin tự khóa chính mình")
    void updateAccountStatus_blockSelf_throwsBadRequest() {
        when(accountRepository.findById(1L)).thenReturn(Optional.of(adminAccount));

        assertThatThrownBy(() -> adminUserService.updateAccountStatus(1L, AccountStatus.BLOCKED, 1L))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("tự khóa tài khoản của chính mình");

        verify(accountRepository, never()).save(any());
    }

    @Test
    @DisplayName("updateAccountStatus() - Chặn khóa tài khoản ADMIN khác")
    void updateAccountStatus_blockOtherAdmin_throwsBadRequest() {
        when(accountRepository.findById(99L)).thenReturn(Optional.of(otherAdminAccount));

        assertThatThrownBy(() -> adminUserService.updateAccountStatus(99L, AccountStatus.BLOCKED, 1L))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("ADMIN");

        verify(accountRepository, never()).save(any());
    }

    @Test
    @DisplayName("updateAccountStatus() - Ném ResourceNotFoundException khi không tìm thấy accountId")
    void updateAccountStatus_notFound_throwsNotFound() {
        when(accountRepository.findById(404L)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> adminUserService.updateAccountStatus(404L, AccountStatus.BLOCKED, 1L))
                .isInstanceOf(ResourceNotFoundException.class);
    }
}
