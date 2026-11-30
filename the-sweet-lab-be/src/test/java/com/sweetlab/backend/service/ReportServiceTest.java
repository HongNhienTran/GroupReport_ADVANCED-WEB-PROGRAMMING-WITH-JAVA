package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.PageResponse;
import com.sweetlab.backend.dto.response.ProductPerformanceResponse;
import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;
import com.sweetlab.backend.entity.Category;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.ProductImage;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.repository.*;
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
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.when;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Unit Tests cho ReportServiceImpl (báo cáo tổng quan, AOV, tăng trưởng, top sản phẩm, hiệu suất sản phẩm).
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
    private ProductVariantRepository productVariantRepository;
    @Mock
    private CategoryRepository categoryRepository;
    @Mock
    private AccountRepository accountRepository;
    @Mock
    private UserBehaviorLogRepository userBehaviorLogRepository;

    @InjectMocks
    private ReportServiceImpl reportService;

    @Test
    @DisplayName("getOverviewReport() - Tổng hợp đúng doanh thu, AOV, tăng trưởng %, xu hướng ngày và top sản phẩm")
    void getOverviewReport_returnsAggregatedMetrics() {
        LocalDateTime from = LocalDateTime.of(2026, 11, 1, 0, 0);
        LocalDateTime to = LocalDateTime.of(2026, 11, 30, 23, 59);

        when(orderRepository.calculateTotalRevenue(from, to)).thenReturn(new BigDecimal("2080000.00"));
        when(orderRepository.count()).thenReturn(4L);
        when(accountRepository.count()).thenReturn(5L);
        when(productRepository.count()).thenReturn(60L);
        when(orderRepository.countCompletedOrders(from, to)).thenReturn(4L);
        when(orderRepository.calculateTotalRevenue(any(LocalDateTime.class), eq(from))).thenReturn(new BigDecimal("1040000.00"));

        when(orderRepository.countOrdersByStatus()).thenReturn(List.<Object[]>of(
                new Object[]{OrderStatus.DELIVERED, 4L}
        ));
        when(orderRepository.getDailyRevenueTrend(from)).thenReturn(List.<Object[]>of(
                new Object[]{LocalDate.of(2026, 11, 17), new BigDecimal("490000.00"), 1L},
                new Object[]{LocalDate.of(2026, 11, 23), new BigDecimal("630000.00"), 1L}
        ));
        when(orderItemRepository.findTopSellingProducts(eq(from), eq(to), any(PageRequest.class))).thenReturn(List.<Object[]>of(
                new Object[]{1L, "Socola Đen Bến Tre 70%", "socola-den-ben-tre-70", "Socola", 4L, new BigDecimal("460000.00")}
        ));
        when(orderItemRepository.findTopRevenueProducts(eq(from), eq(to), any(PageRequest.class))).thenReturn(List.<Object[]>of(
                new Object[]{1L, "Socola Đen Bến Tre 70%", "socola-den-ben-tre-70", "Socola", 4L, new BigDecimal("460000.00")}
        ));
        when(orderItemRepository.findRevenueByCategory(from, to)).thenReturn(List.<Object[]>of(
                new Object[]{1L, "Socola", new BigDecimal("2080000.00"), 4L}
        ));
        when(categoryRepository.findAll()).thenReturn(List.of(
                Category.builder().id(1L).name("Socola").build()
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
        assertThat(report.getAverageOrderValue()).isEqualByComparingTo("520000.00");
        assertThat(report.getRevenueGrowthPercent()).isEqualTo(100.0);
        assertThat(report.getTotalOrders()).isEqualTo(4L);
        assertThat(report.getTotalUsers()).isEqualTo(5L);
        assertThat(report.getTotalProducts()).isEqualTo(60L);
        assertThat(report.getOrdersByStatus().get(OrderStatus.DELIVERED)).isEqualTo(4L);
        assertThat(report.getOrdersByStatus().get(OrderStatus.CANCELLED)).isEqualTo(0L);
        assertThat(report.getRevenueTrend()).hasSize(2);
        assertThat(report.getTopSellingProducts()).hasSize(1);
        assertThat(report.getTopRevenueProducts()).hasSize(1);
        assertThat(report.getRevenueByCategory()).hasSize(1);
    }

    @Test
    @DisplayName("getTopSellingProducts() - Giới hạn limit tối thiểu là 1 và trả về danh sách rỗng nếu chưa có dữ liệu")
    void getTopSellingProducts_handlesLimitAndEmpty() {
        when(orderItemRepository.findTopSellingProducts(any(), any(), any(PageRequest.class))).thenReturn(List.of());

        List<TopSellingProductResponse> result = reportService.getTopSellingProducts(0);

        assertThat(result).isEmpty();
    }

    @Test
    @DisplayName("getProductsPerformance() - Tính đúng tỷ lệ chuyển đổi, đóng góp doanh thu và phân trang")
    void getProductsPerformance_returnsRankedPage() {
        LocalDateTime from = LocalDateTime.of(2026, 11, 1, 0, 0);
        LocalDateTime to = LocalDateTime.of(2026, 11, 30, 23, 59);

        Category category = Category.builder().id(1L).name("Socola").build();
        Product p1 = Product.builder().id(1L).name("Socola Bến Tre").slug("socola-ben-tre").category(category).images(List.of()).variants(List.of()).build();
        Product p2 = Product.builder().id(2L).name("Kẹo Dẻo Dâu").slug("keo-deo-dau").category(category).images(List.of()).variants(List.of()).build();

        when(productRepository.findAll()).thenReturn(List.of(p1, p2));
        when(orderItemRepository.findProductSalesSummaries(from, to)).thenReturn(List.<Object[]>of(
                new Object[]{1L, 10L, new BigDecimal("1000000.00")},
                new Object[]{2L, 5L, new BigDecimal("500000.00")}
        ));
        when(userBehaviorLogRepository.countViewsByProduct(from, to)).thenReturn(List.<Object[]>of(
                new Object[]{1L, 100L},
                new Object[]{2L, 50L}
        ));
        when(productVariantRepository.countAndStockByProductId()).thenReturn(List.<Object[]>of(
                new Object[]{1L, 2, 50},
                new Object[]{2L, 1, 30}
        ));

        PageResponse<ProductPerformanceResponse> res = reportService.getProductsPerformance(
                from, to, null, null, "revenue", "desc", PageRequest.of(0, 10)
        );

        assertThat(res.getContent()).hasSize(2);
        ProductPerformanceResponse top1 = res.getContent().get(0);
        assertThat(top1.getProductId()).isEqualTo(1L);
        assertThat(top1.getTotalSold()).isEqualTo(10L);
        assertThat(top1.getTotalRevenue()).isEqualByComparingTo("1000000.00");
        assertThat(top1.getViewCount()).isEqualTo(100L);
        assertThat(top1.getConversionRate()).isEqualTo(10.0); // 10 / 100 * 100%
        assertThat(top1.getTotalStock()).isEqualTo(50);
    }
}
