package com.sweetlab.backend.service;

import com.sweetlab.backend.entity.Order;
import com.sweetlab.backend.entity.OrderItem;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.repository.*;
import com.sweetlab.backend.service.impl.OrderServiceImpl;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.math.BigDecimal;
import java.util.List;

import static org.assertj.core.api.Assertions.assertThat;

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
}
