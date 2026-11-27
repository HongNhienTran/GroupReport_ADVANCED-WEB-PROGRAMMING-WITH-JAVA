package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.*;
import com.sweetlab.backend.dto.response.AuthResponse;
import com.sweetlab.backend.entity.Account;
import com.sweetlab.backend.entity.AuthToken;
import com.sweetlab.backend.entity.Cart;
import com.sweetlab.backend.entity.User;
import com.sweetlab.backend.enums.AccountStatus;
import com.sweetlab.backend.enums.TokenType;
import com.sweetlab.backend.enums.UserRole;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ForbiddenException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.exception.UnauthorizedException;
import com.sweetlab.backend.mapper.AuthMapper;
import com.sweetlab.backend.repository.AccountRepository;
import com.sweetlab.backend.repository.AuthTokenRepository;
import com.sweetlab.backend.repository.CartRepository;
import com.sweetlab.backend.repository.UserRepository;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.security.JwtService;
import com.sweetlab.backend.service.impl.AuthServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.security.authentication.AuthenticationManager;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.crypto.password.PasswordEncoder;

import java.time.LocalDateTime;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.anyMap;
import static org.mockito.Mockito.*;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Unit Tests cho AuthServiceImpl (đăng ký, đăng nhập, refresh token, đăng xuất, đổi/quên mật khẩu).
 */
@ExtendWith(MockitoExtension.class)
class AuthServiceTest {

    @Mock
    private AccountRepository accountRepository;
    @Mock
    private UserRepository userRepository;
    @Mock
    private CartRepository cartRepository;
    @Mock
    private AuthTokenRepository authTokenRepository;
    @Mock
    private PasswordEncoder passwordEncoder;
    @Mock
    private AuthenticationManager authenticationManager;
    @Mock
    private JwtService jwtService;
    @Mock
    private AuthMapper authMapper;

    @InjectMocks
    private AuthServiceImpl authService;

    private Account activeAccount;
    private User sampleUser;

    @BeforeEach
    void setUp() {
        activeAccount = Account.builder()
                .id(2L)
                .email("minhanh.nguyen@gmail.com")
                .phone("0902000002")
                .passwordHash("encoded-password")
                .role(UserRole.CUSTOMER)
                .status(AccountStatus.ACTIVE)
                .build();

        sampleUser = User.builder()
                .id(2L)
                .account(activeAccount)
                .fullName("Nguyễn Minh Anh")
                .build();
    }

    @Test
    @DisplayName("register() - Tạo Account, User, Cart và trả về JWT thành công")
    void register_success() {
        RegisterRequest req = new RegisterRequest();
        req.setFullName("Nguyễn Minh Anh");
        req.setEmail("MinhAnh.Nguyen@gmail.com");
        req.setPhone("0902000002");
        req.setPassword("SweetLab@2026");

        when(accountRepository.existsByEmail(req.getEmail())).thenReturn(false);
        when(accountRepository.existsByPhone(req.getPhone())).thenReturn(false);
        when(passwordEncoder.encode("SweetLab@2026")).thenReturn("encoded-password");
        when(accountRepository.save(any(Account.class))).thenReturn(activeAccount);
        when(userRepository.save(any(User.class))).thenReturn(sampleUser);
        when(jwtService.generateToken(anyMap(), any(CustomUserDetails.class))).thenReturn("mock-jwt-token");
        when(jwtService.getExpirationMs()).thenReturn(86400000L);
        when(jwtService.getRefreshExpirationMs()).thenReturn(604800000L);
        when(authMapper.toUserSummary(activeAccount, sampleUser)).thenReturn(
                AuthResponse.UserSummary.builder()
                        .accountId(2L)
                        .userId(2L)
                        .email("minhanh.nguyen@gmail.com")
                        .role(UserRole.CUSTOMER)
                        .status(AccountStatus.ACTIVE)
                        .build()
        );

        AuthResponse response = authService.register(req);

        assertThat(response.getAccessToken()).isEqualTo("mock-jwt-token");
        assertThat(response.getRefreshToken()).isNotBlank();
        assertThat(response.getTokenType()).isEqualTo("Bearer");
        assertThat(response.getUser().getEmail()).isEqualTo("minhanh.nguyen@gmail.com");

        verify(cartRepository).save(any(Cart.class));
        verify(authTokenRepository).save(any(AuthToken.class));
    }

    @Test
    @DisplayName("register() - Ném BadRequestException khi email đã tồn tại")
    void register_duplicateEmail_throwsBadRequest() {
        RegisterRequest req = new RegisterRequest();
        req.setEmail("minhanh.nguyen@gmail.com");
        req.setPhone("0902000002");

        when(accountRepository.existsByEmail(req.getEmail())).thenReturn(true);

        assertThatThrownBy(() -> authService.register(req))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("Email is already registered");

        verify(accountRepository, never()).save(any());
    }

    @Test
    @DisplayName("register() - Ném BadRequestException khi số điện thoại đã tồn tại")
    void register_duplicatePhone_throwsBadRequest() {
        RegisterRequest req = new RegisterRequest();
        req.setEmail("new@gmail.com");
        req.setPhone("0902000002");

        when(accountRepository.existsByEmail(req.getEmail())).thenReturn(false);
        when(accountRepository.existsByPhone(req.getPhone())).thenReturn(true);

        assertThatThrownBy(() -> authService.register(req))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("Phone number is already registered");

        verify(accountRepository, never()).save(any());
    }

    @Test
    @DisplayName("login() - Xác thực thành công, cập nhật lastLoginAt và cấp token")
    void login_success() {
        LoginRequest req = new LoginRequest();
        req.setEmail("minhanh.nguyen@gmail.com");
        req.setPassword("SweetLab@2026");

        when(accountRepository.findByEmail("minhanh.nguyen@gmail.com")).thenReturn(Optional.of(activeAccount));
        when(userRepository.findByAccountId(2L)).thenReturn(Optional.of(sampleUser));
        when(jwtService.generateToken(anyMap(), any(CustomUserDetails.class))).thenReturn("access-token-123");
        when(jwtService.getExpirationMs()).thenReturn(86400000L);
        when(jwtService.getRefreshExpirationMs()).thenReturn(604800000L);

        AuthResponse response = authService.login(req);

        assertThat(response.getAccessToken()).isEqualTo("access-token-123");
        assertThat(activeAccount.getLastLoginAt()).isNotNull();
        verify(authenticationManager).authenticate(any(UsernamePasswordAuthenticationToken.class));
        verify(accountRepository).save(activeAccount);
    }

    @Test
    @DisplayName("refreshToken() - Xoay vòng refresh token thành công khi token hợp lệ")
    void refreshToken_success() {
        AuthToken storedToken = AuthToken.builder()
                .id(1L)
                .account(activeAccount)
                .type(TokenType.REFRESH_TOKEN)
                .tokenValue("valid-refresh-token")
                .expiredAt(LocalDateTime.now().plusDays(5))
                .isUsed(false)
                .build();

        RefreshTokenRequest req = new RefreshTokenRequest();
        req.setRefreshToken("valid-refresh-token");

        when(authTokenRepository.findByTokenValueAndType("valid-refresh-token", TokenType.REFRESH_TOKEN))
                .thenReturn(Optional.of(storedToken));
        when(userRepository.findByAccountId(2L)).thenReturn(Optional.of(sampleUser));
        when(jwtService.generateToken(anyMap(), any(CustomUserDetails.class))).thenReturn("new-access-token");
        when(jwtService.getExpirationMs()).thenReturn(86400000L);
        when(jwtService.getRefreshExpirationMs()).thenReturn(604800000L);

        AuthResponse response = authService.refreshToken(req);

        assertThat(storedToken.isUsed()).isTrue();
        assertThat(response.getAccessToken()).isEqualTo("new-access-token");
        verify(authTokenRepository, times(2)).save(any(AuthToken.class));
    }

    @Test
    @DisplayName("refreshToken() - Ném ForbiddenException khi tài khoản đang bị BLOCKED")
    void refreshToken_blockedAccount_throwsForbidden() {
        activeAccount.setStatus(AccountStatus.BLOCKED);
        AuthToken storedToken = AuthToken.builder()
                .account(activeAccount)
                .type(TokenType.REFRESH_TOKEN)
                .tokenValue("blocked-user-token")
                .expiredAt(LocalDateTime.now().plusDays(1))
                .isUsed(false)
                .build();

        RefreshTokenRequest req = new RefreshTokenRequest();
        req.setRefreshToken("blocked-user-token");

        when(authTokenRepository.findByTokenValueAndType("blocked-user-token", TokenType.REFRESH_TOKEN))
                .thenReturn(Optional.of(storedToken));

        assertThatThrownBy(() -> authService.refreshToken(req))
                .isInstanceOf(ForbiddenException.class)
                .hasMessageContaining("Account is not active");
    }

    @Test
    @DisplayName("refreshToken() - Ném UnauthorizedException khi token đã hết hạn")
    void refreshToken_expiredToken_throwsUnauthorized() {
        AuthToken expiredToken = AuthToken.builder()
                .account(activeAccount)
                .type(TokenType.REFRESH_TOKEN)
                .tokenValue("expired-token")
                .expiredAt(LocalDateTime.now().minusMinutes(5))
                .isUsed(false)
                .build();

        RefreshTokenRequest req = new RefreshTokenRequest();
        req.setRefreshToken("expired-token");

        when(authTokenRepository.findByTokenValueAndType("expired-token", TokenType.REFRESH_TOKEN))
                .thenReturn(Optional.of(expiredToken));

        assertThatThrownBy(() -> authService.refreshToken(req))
                .isInstanceOf(UnauthorizedException.class);
    }

    @Test
    @DisplayName("logout() - Đánh dấu refresh token đã sử dụng")
    void logout_marksTokenUsed() {
        AuthToken token = AuthToken.builder()
                .tokenValue("logout-token")
                .type(TokenType.REFRESH_TOKEN)
                .isUsed(false)
                .build();

        RefreshTokenRequest req = new RefreshTokenRequest();
        req.setRefreshToken("logout-token");

        when(authTokenRepository.findByTokenValueAndType("logout-token", TokenType.REFRESH_TOKEN))
                .thenReturn(Optional.of(token));

        authService.logout(req);

        assertThat(token.isUsed()).isTrue();
        verify(authTokenRepository).save(token);
    }

    @Test
    @DisplayName("changePassword() - Ném BadRequestException khi mật khẩu cũ không khớp")
    void changePassword_wrongOldPassword_throwsBadRequest() {
        ChangePasswordRequest req = new ChangePasswordRequest();
        req.setOldPassword("wrong-pass");
        req.setNewPassword("NewPass@2026");

        when(accountRepository.findByEmail("minhanh.nguyen@gmail.com")).thenReturn(Optional.of(activeAccount));
        when(passwordEncoder.matches("wrong-pass", "encoded-password")).thenReturn(false);

        assertThatThrownBy(() -> authService.changePassword("minhanh.nguyen@gmail.com", req))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("Current password is incorrect");
    }

    @Test
    @DisplayName("forgotPassword() - Tạo token PASSWORD_RESET có hiệu lực 15 phút")
    void forgotPassword_createsResetToken() {
        ForgotPasswordRequest req = new ForgotPasswordRequest();
        req.setEmail("minhanh.nguyen@gmail.com");

        when(accountRepository.findByEmail("minhanh.nguyen@gmail.com")).thenReturn(Optional.of(activeAccount));

        authService.forgotPassword(req);

        ArgumentCaptor<AuthToken> captor = ArgumentCaptor.forClass(AuthToken.class);
        verify(authTokenRepository).save(captor.capture());
        assertThat(captor.getValue().getType()).isEqualTo(TokenType.PASSWORD_RESET);
        assertThat(captor.getValue().isUsed()).isFalse();
    }

    @Test
    @DisplayName("forgotPassword() - Ném ResourceNotFoundException khi email không tồn tại")
    void forgotPassword_unknownEmail_throwsNotFound() {
        ForgotPasswordRequest req = new ForgotPasswordRequest();
        req.setEmail("unknown@gmail.com");

        when(accountRepository.findByEmail("unknown@gmail.com")).thenReturn(Optional.empty());

        assertThatThrownBy(() -> authService.forgotPassword(req))
                .isInstanceOf(ResourceNotFoundException.class);
    }
}
