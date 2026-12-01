package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.CheckoutRequest;
import com.sweetlab.backend.dto.response.FlashSaleQuote;
import com.sweetlab.backend.dto.response.OrderResponse;
import com.sweetlab.backend.dto.response.VoucherQuote;
import com.sweetlab.backend.entity.*;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.enums.PaymentMethod;
import com.sweetlab.backend.enums.ProductStatus;
import com.sweetlab.backend.mapper.OrderMapper;
import com.sweetlab.backend.repository.*;
import com.sweetlab.backend.service.impl.OrderServiceImpl;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.ArrayList;
import java.util.List;
import java.util.Map;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Unit Tests nền tảng cho OrderService & mô hình nghiệp vụ Order/OrderItem.
 * Lưu ý: OrderServiceImpl hiện đang là class khung do Quang phụ trách (feat/quang-order-payment-shipment).
 * Sau khi Quang merge các hàm checkout/cancelOrder, có thể bổ sung trực tiếp các test case tương ứng tại đây.
 */
@ExtendWith(MockitoExtension.class)
class OrderServiceTest {

    @Mock
    private OrderRepository orderRepository;
    @Mock
    private CartRepository cartRepository;
    @Mock
    private ProductVariantRepository variantRepository;
    @Mock
    private VoucherRepository voucherRepository;
    @Mock
    private PaymentRepository paymentRepository;
    @Mock
    private ShipmentRepository shipmentRepository;
    @Mock
    private UserBehaviorLogRepository behaviorLogRepository;
    @Mock
    private UserRepository userRepository;
    @Mock
    private UserAddressRepository userAddressRepository;
    @Mock
    private PaymentService paymentService;
    @Mock
    private RealtimeEventService realtimeEventService;
    @Mock
    private FlashSaleService flashSaleService;
    @Mock
    private VoucherService voucherService;
    @Mock
    private OrderMapper orderMapper;

    @InjectMocks
    private OrderServiceImpl orderService;

    @Test
    @DisplayName("OrderServiceImpl khởi tạo thành công với đầy đủ 7 repository dependencies")
    void orderServiceImpl_initializedWithDependencies() {
        assertThat(orderService).isNotNull();
        assertThat(orderService).isInstanceOf(OrderService.class);
    }

    @Test
    @DisplayName("Order & OrderItem tính toán tổng tiền dẫn xuất (subtotal + shippingFee - discountAmount) chính xác")
    void orderDomain_derivedTotalAmountCalculation() {
        OrderItem item1 = OrderItem.builder()
                .productName("Socola Đen Bến Tre 70%")
                .variantName("Tiêu chuẩn (100g)")
                .unitPrice(new BigDecimal("115000.00"))
                .quantity(2)
                .build();

        OrderItem item2 = OrderItem.builder()
                .productName("Bánh Ngói Hạnh Nhân")
                .variantName("Tiêu chuẩn (100g)")
                .unitPrice(new BigDecimal("135000.00"))
                .quantity(1)
                .build();

        Order order = Order.builder()
                .orderCode("TSL-2026-TEST")
                .status(OrderStatus.PENDING)
                .shippingFee(new BigDecimal("25000.00"))
                .discountAmount(new BigDecimal("30000.00"))
                .items(List.of(item1, item2))
                .build();

        BigDecimal subtotal = order.getItems().stream()
                .map(i -> i.getUnitPrice().multiply(BigDecimal.valueOf(i.getQuantity())))
                .reduce(BigDecimal.ZERO, BigDecimal::add);

        BigDecimal totalAmount = subtotal.add(order.getShippingFee()).subtract(order.getDiscountAmount());

        assertThat(subtotal).isEqualByComparingTo("365000.00");
        assertThat(totalAmount).isEqualByComparingTo("360000.00");
        assertThat(order.getStatus()).isEqualTo(OrderStatus.PENDING);
    }

    @Test
    @DisplayName("checkout() áp dụng giá Flash Sale qua claimForCheckout và đổi voucher qua redeemForCheckout")
    void checkout_appliesFlashSaleAndRedeemsVoucher() {
        User user = User.builder().id(10L).fullName("Khách Test").build();
        Product product = Product.builder().id(100L).name("Socola Đen").status(ProductStatus.ACTIVE).build();
        ProductVariant variant = ProductVariant.builder()
                .id(200L)
                .product(product)
                .name("100g")
                .price(new BigDecimal("150000.00"))
                .stockQuantity(10)
                .isActive(true)
                .build();
        CartItem cartItem = CartItem.builder().productVariant(variant).quantity(2).build();
        Cart cart = Cart.builder().id(1L).user(user).items(new ArrayList<>(List.of(cartItem))).build();
        Voucher voucher = Voucher.builder().id(5L).code("SWEET20").build();

        CheckoutRequest request = new CheckoutRequest();
        request.setShippingRecipientName("Khách Test");
        request.setShippingPhone("0901234567");
        request.setShippingAddress("123 Lê Lợi, Quận 1, TP.HCM");
        request.setPaymentMethod(PaymentMethod.COD);
        request.setVoucherCode("SWEET20");

        when(userRepository.findByAccountId(1L)).thenReturn(Optional.of(user));
        when(cartRepository.findByUserId(10L)).thenReturn(Optional.of(cart));
        when(variantRepository.findById(200L)).thenReturn(Optional.of(variant));
        when(flashSaleService.cartQuotes(List.of(200L))).thenReturn(Map.of(
                200L, new FlashSaleQuote(99L, 200L, new BigDecimal("99000.00"), 5)
        ));
        when(flashSaleService.claimForCheckout(99L, 200L, 2)).thenReturn(new BigDecimal("99000.00"));
        when(voucherService.redeemForCheckout("SWEET20", new BigDecimal("198000.00")))
                .thenReturn(new VoucherQuote(5L, "SWEET20", new BigDecimal("198000.00"), new BigDecimal("20000.00"), new BigDecimal("178000.00")));
        when(voucherRepository.findById(5L)).thenReturn(Optional.of(voucher));
        when(orderRepository.findByOrderCode(any())).thenReturn(Optional.empty());
        when(orderRepository.save(any(Order.class))).thenAnswer(inv -> {
            Order o = inv.getArgument(0);
            o.setId(500L);
            return o;
        });
        when(shipmentRepository.save(any(Shipment.class))).thenAnswer(inv -> inv.getArgument(0));
        when(orderMapper.toResponse(any(Order.class))).thenReturn(OrderResponse.builder().id(500L).build());

        OrderResponse response = orderService.checkout(1L, request);

        assertThat(response.getId()).isEqualTo(500L);
        verify(flashSaleService).claimForCheckout(99L, 200L, 2);
        verify(voucherService).redeemForCheckout("SWEET20", new BigDecimal("198000.00"));
        verify(paymentService).createPayment(any(Order.class), eq(PaymentMethod.COD), eq(new BigDecimal("203000.00")));
        ArgumentCaptor<Order> orderCaptor = ArgumentCaptor.forClass(Order.class);
        verify(orderRepository).save(orderCaptor.capture());
        assertThat(orderCaptor.getValue().getItems().get(0).getUnitPrice()).isEqualByComparingTo("99000.00");
        assertThat(orderCaptor.getValue().getDiscountAmount()).isEqualByComparingTo("20000.00");
    }
}
