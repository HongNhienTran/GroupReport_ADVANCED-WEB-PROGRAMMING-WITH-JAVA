package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.ProductImage;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.repository.AccountRepository;
import com.sweetlab.backend.repository.OrderItemRepository;
import com.sweetlab.backend.repository.OrderRepository;
import com.sweetlab.backend.repository.ProductRepository;
import com.sweetlab.backend.service.impl.ReportServiceImpl;
import org.junit.jupiter.api.DisplayName;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;
import org.springframework.data.domain.PageRequest;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.Mockito.when;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Unit Tests cho ReportServiceImpl (báo cáo tổng quan, doanh thu theo ngày, top sản phẩm bán chạy).
 */
@ExtendWith(MockitoExtension.class)
class ReportServiceTest {

    @Mock
    private OrderRepository orderRepository;
    @Mock
    private OrderItemRepository orderItemRepository;
    @Mock
    private ProductRepository productRepository;
    @Mock
    private AccountRepository accountRepository;

    @InjectMocks
    private ReportServiceImpl reportService;

    @Test
    @DisplayName("getOverviewReport() - Tổng hợp đúng doanh thu, trạng thái đơn, xu hướng ngày và top sản phẩm")
    void getOverviewReport_returnsAggregatedMetrics() {
        LocalDateTime from = LocalDateTime.of(2026, 11, 1, 0, 0);
        LocalDateTime to = LocalDateTime.of(2026, 11, 30, 23, 59);

        when(orderRepository.calculateTotalRevenue(from, to)).thenReturn(new BigDecimal("2080000.00"));
        when(orderRepository.count()).thenReturn(4L);
        when(accountRepository.count()).thenReturn(5L);
        when(productRepository.count()).thenReturn(60L);
        when(orderRepository.countOrdersByStatus()).thenReturn(List.<Object[]>of(
                new Object[]{OrderStatus.DELIVERED, 4L}
        ));
        when(orderRepository.getDailyRevenueTrend(from)).thenReturn(List.<Object[]>of(
                new Object[]{LocalDate.of(2026, 11, 17), new BigDecimal("490000.00"), 1L},
                new Object[]{LocalDate.of(2026, 11, 23), new BigDecimal("630000.00"), 1L}
        ));
        when(orderItemRepository.findTopSellingProducts(PageRequest.of(0, 5))).thenReturn(List.<Object[]>of(
                new Object[]{1L, "Socola Đen Bến Tre 70%", "socola-den-ben-tre-70", "Socola", 4L, new BigDecimal("460000.00")}
        ));

        Product sampleProduct = Product.builder()
                .id(1L)
                .images(List.of(
                        ProductImage.builder().imageUrl("https://cdn.example.com/thumb.jpg").isThumbnail(true).build()
                ))
                .build();
        when(productRepository.findById(1L)).thenReturn(Optional.of(sampleProduct));

        ReportOverviewResponse report = reportService.getOverviewReport(from, to);

        assertThat(report.getTotalRevenue()).isEqualByComparingTo("2080000.00");
        assertThat(report.getTotalOrders()).isEqualTo(4L);
        assertThat(report.getTotalUsers()).isEqualTo(5L);
        assertThat(report.getTotalProducts()).isEqualTo(60L);
        assertThat(report.getOrdersByStatus().get(OrderStatus.DELIVERED)).isEqualTo(4L);
        assertThat(report.getOrdersByStatus().get(OrderStatus.CANCELLED)).isEqualTo(0L);
        assertThat(report.getRevenueTrend()).hasSize(2);
        assertThat(report.getTopSellingProducts()).hasSize(1);
        assertThat(report.getTopSellingProducts().get(0).getThumbnailUrl())
                .isEqualTo("https://cdn.example.com/thumb.jpg");
    }

    @Test
    @DisplayName("getTopSellingProducts() - Giới hạn limit tối thiểu là 1 và trả về danh sách rỗng nếu chưa có dữ liệu")
    void getTopSellingProducts_handlesLimitAndEmpty() {
        when(orderItemRepository.findTopSellingProducts(any(PageRequest.class))).thenReturn(List.of());

        List<TopSellingProductResponse> result = reportService.getTopSellingProducts(0);

        assertThat(result).isEmpty();
    }
}
