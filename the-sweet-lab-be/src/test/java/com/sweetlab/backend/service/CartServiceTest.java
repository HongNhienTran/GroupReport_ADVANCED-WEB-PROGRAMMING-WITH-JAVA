package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.CartItemRequest;
import com.sweetlab.backend.dto.request.UpdateCartItemRequest;
import com.sweetlab.backend.dto.response.CartResponse;
import com.sweetlab.backend.entity.*;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.mapper.CartMapper;
import com.sweetlab.backend.repository.*;
import com.sweetlab.backend.service.impl.CartServiceImpl;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.Optional;
import java.util.Map;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.*;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Unit Tests cho CartServiceImpl (giỏ hàng user/guest, kiểm tra tồn kho, gộp giỏ hàng).
 */
@ExtendWith(MockitoExtension.class)
class CartServiceTest {

    @Mock
    private CartRepository cartRepository;

    @Mock
    private UserRepository userRepository;

    @Mock
    private ProductRepository productRepository;

    @Mock
    private ProductVariantRepository variantRepository;

    @Mock
    private UserBehaviorLogRepository behaviorLogRepository;

    @Mock
    private CartMapper cartMapper;

    @Mock
    private FlashSaleService flashSales;

    @InjectMocks
    private CartServiceImpl cartService;

    private User sampleUser;
    private Cart userCart;
    private ProductVariant activeVariant;

    @BeforeEach
    void setUp() {
        sampleUser = User.builder()
                .id(2L)
                .fullName("Nguyễn Minh Anh")
                .build();

        userCart = Cart.builder()
                .id(10L)
                .user(sampleUser)
                .items(new ArrayList<>())
                .build();

        Product product = Product.builder()
                .id(1L)
                .name("Socola Đen Bến Tre 70%")
                .build();

        activeVariant = ProductVariant.builder()
                .id(100L)
                .product(product)
                .name("Tiêu chuẩn (100g)")
                .price(new BigDecimal("115000.00"))
                .stockQuantity(10)
                .isActive(true)
                .build();
    }

    @Test
    @DisplayName("getCart() - Ném BadRequestException khi thiếu cả accountId và guestSessionId")
    void getCart_missingAccountAndGuest_throwsBadRequest() {
        assertThatThrownBy(() -> cartService.getCart(null, "   "))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("guestSessionId is required");
    }

    @Test
    @DisplayName("addItem() - Thêm sản phẩm mới vào giỏ và ghi nhận hành vi ADD_TO_CART")
    void addItem_newItem_success() {
        CartItemRequest req = new CartItemRequest();
        req.setVariantId(100L);
        req.setQuantity(2);

        when(userRepository.findByAccountId(2L))
                .thenReturn(Optional.of(sampleUser));

        when(cartRepository.findByUserId(2L))
                .thenReturn(Optional.of(userCart));

        when(variantRepository.findById(100L))
                .thenReturn(Optional.of(activeVariant));

        when(cartRepository.save(userCart))
                .thenReturn(userCart);

        when(cartMapper.toResponse(userCart, Map.of()))
                .thenReturn(CartResponse.builder()
                        .cartId(10L)
                        .totalQuantity(2)
                        .build());

        CartResponse response = cartService.addItem(2L, req);

        assertThat(response.getTotalQuantity()).isEqualTo(2);
        assertThat(userCart.getItems()).hasSize(1);
        assertThat(userCart.getItems().get(0).getQuantity()).isEqualTo(2);

        verify(behaviorLogRepository).save(any(UserBehaviorLog.class));
    }

    @Test
    @DisplayName("addItem() - Ném BadRequestException khi biến thể không còn hoạt động")
    void addItem_inactiveVariant_throwsBadRequest() {
        activeVariant.setActive(false);

        CartItemRequest req = new CartItemRequest();
        req.setVariantId(100L);
        req.setQuantity(1);

        when(userRepository.findByAccountId(2L))
                .thenReturn(Optional.of(sampleUser));

        when(cartRepository.findByUserId(2L))
                .thenReturn(Optional.of(userCart));

        when(variantRepository.findById(100L))
                .thenReturn(Optional.of(activeVariant));

        assertThatThrownBy(() -> cartService.addItem(2L, req))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("no longer active");
    }

    @Test
    @DisplayName("addItem() - Ném BadRequestException khi số lượng vượt quá tồn kho")
    void addItem_exceedsStock_throwsBadRequest() {
        CartItemRequest req = new CartItemRequest();
        req.setVariantId(100L);
        req.setQuantity(15);

        when(userRepository.findByAccountId(2L))
                .thenReturn(Optional.of(sampleUser));

        when(cartRepository.findByUserId(2L))
                .thenReturn(Optional.of(userCart));

        when(variantRepository.findById(100L))
                .thenReturn(Optional.of(activeVariant));

        assertThatThrownBy(() -> cartService.addItem(2L, req))
                .isInstanceOf(BadRequestException.class)
                .hasMessageContaining("exceeds available stock");
    }

    @Test
    @DisplayName("updateItemQuantity() - Xóa item khỏi giỏ nếu số lượng cập nhật <= 0")
    void updateItemQuantity_zeroRemovesItem() {
        CartItem existing = CartItem.builder()
                .id(new CartItemId(10L, 100L))
                .cart(userCart)
                .productVariant(activeVariant)
                .quantity(2)
                .build();

        userCart.getItems().add(existing);

        UpdateCartItemRequest req = new UpdateCartItemRequest();
        req.setQuantity(0);

        when(userRepository.findByAccountId(2L))
                .thenReturn(Optional.of(sampleUser));

        when(cartRepository.findByUserId(2L))
                .thenReturn(Optional.of(userCart));

        when(cartRepository.save(userCart))
                .thenReturn(userCart);

        when(cartMapper.toResponse(userCart, Map.of()))
                .thenReturn(CartResponse.builder()
                        .cartId(10L)
                        .totalQuantity(0)
                        .build());

        cartService.updateItemQuantity(2L, 100L, req);

        assertThat(userCart.getItems()).isEmpty();
    }

    @Test
    @DisplayName("updateItemQuantity() - Ném ResourceNotFoundException khi không có item trong giỏ")
    void updateItemQuantity_itemNotFound_throwsNotFound() {
        UpdateCartItemRequest req = new UpdateCartItemRequest();
        req.setQuantity(3);

        when(userRepository.findByAccountId(2L))
                .thenReturn(Optional.of(sampleUser));

        when(cartRepository.findByUserId(2L))
                .thenReturn(Optional.of(userCart));

        assertThatThrownBy(() -> cartService.updateItemQuantity(2L, 999L, req))
                .isInstanceOf(ResourceNotFoundException.class);
    }

    @Test
    @DisplayName("mergeGuestCart() - Gộp sản phẩm giỏ khách vãng lai vào giỏ user (giới hạn theo tồn kho) và xóa giỏ tạm")
    void mergeGuestCart_capsAtStockAndDeletesGuestCart() {
        CartItem userItem = CartItem.builder()
                .id(new CartItemId(10L, 100L))
                .cart(userCart)
                .productVariant(activeVariant)
                .quantity(7)
                .build();

        userCart.getItems().add(userItem);

        Cart guestCart = Cart.builder()
                .id(20L)
                .guestSessionId("guest-abc")
                .items(new ArrayList<>())
                .build();

        guestCart.getItems().add(CartItem.builder()
                .id(new CartItemId(20L, 100L))
                .cart(guestCart)
                .productVariant(activeVariant)
                .quantity(6) // 7 + 6 = 13 -> capped at stock 10
                .build());

        when(userRepository.findByAccountId(2L))
                .thenReturn(Optional.of(sampleUser));

        when(cartRepository.findByUserId(2L))
                .thenReturn(Optional.of(userCart));

        when(cartRepository.findByGuestSessionId("guest-abc"))
                .thenReturn(Optional.of(guestCart));

        when(cartRepository.save(userCart))
                .thenReturn(userCart);

        when(cartMapper.toResponse(userCart, Map.of()))
                .thenReturn(CartResponse.builder()
                        .cartId(10L)
                        .totalQuantity(10)
                        .build());

        CartResponse response = cartService.mergeGuestCart(2L, "guest-abc");

        assertThat(response.getTotalQuantity()).isEqualTo(10);
        assertThat(userCart.getItems().get(0).getQuantity()).isEqualTo(10);

        verify(cartRepository).delete(guestCart);
    }
}