package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.response.ReportOverviewResponse;
import com.sweetlab.backend.dto.response.TopSellingProductResponse;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.ProductImage;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.repository.*;
import com.sweetlab.backend.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageRequest;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Triển khai thống kê doanh thu và đơn hàng từ OrderRepository, OrderItemRepository, ProductRepository, AccountRepository.
 */
@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final ProductRepository productRepository;
    private final AccountRepository accountRepository;

    @Override
    @Transactional(readOnly = true)
    public ReportOverviewResponse getOverviewReport(LocalDateTime fromDate, LocalDateTime toDate) {
        BigDecimal totalRevenue = orderRepository.calculateTotalRevenue(fromDate, toDate);
        long totalOrders = orderRepository.count();
        long totalUsers = accountRepository.count();
        long totalProducts = productRepository.count();

        // 1. Thống kê số lượng đơn theo từng trạng thái
        Map<OrderStatus, Long> ordersByStatus = new EnumMap<>(OrderStatus.class);
        for (OrderStatus status : OrderStatus.values()) {
            ordersByStatus.put(status, 0L);
        }
        List<Object[]> statusRows = orderRepository.countOrdersByStatus();
        for (Object[] row : statusRows) {
            OrderStatus status = (OrderStatus) row[0];
            Long count = ((Number) row[1]).longValue();
            ordersByStatus.put(status, count);
        }

        // 2. Xu hướng doanh thu theo ngày (mặc định 30 ngày gần nhất nếu không chỉ định fromDate)
        LocalDateTime trendStart = fromDate != null ? fromDate : LocalDateTime.now().minusDays(30);
        List<Object[]> trendRows = orderRepository.getDailyRevenueTrend(trendStart);
        List<ReportOverviewResponse.DailyRevenuePoint> revenueTrend = new ArrayList<>();
        for (Object[] row : trendRows) {
            LocalDate date = (LocalDate) row[0];
            BigDecimal rev = (BigDecimal) row[1];
            long count = ((Number) row[2]).longValue();
            revenueTrend.add(ReportOverviewResponse.DailyRevenuePoint.builder()
                    .date(date)
                    .revenue(rev)
                    .orderCount(count)
                    .build());
        }

        // 3. Top 5 sản phẩm bán chạy nhất
        List<TopSellingProductResponse> topProducts = getTopSellingProducts(5);

        return ReportOverviewResponse.builder()
                .totalRevenue(totalRevenue)
                .totalOrders(totalOrders)
                .totalUsers(totalUsers)
                .totalProducts(totalProducts)
                .ordersByStatus(ordersByStatus)
                .revenueTrend(revenueTrend)
                .topSellingProducts(topProducts)
                .build();
    }

    @Override
    @Transactional(readOnly = true)
    public List<TopSellingProductResponse> getTopSellingProducts(int limit) {
        List<Object[]> rows = orderItemRepository.findTopSellingProducts(PageRequest.of(0, Math.max(1, limit)));
        List<TopSellingProductResponse> result = new ArrayList<>();

        for (Object[] row : rows) {
            Long productId = (Long) row[0];
            String name = (String) row[1];
            String slug = (String) row[2];
            String categoryName = (String) row[3];
            long totalSold = ((Number) row[4]).longValue();
            BigDecimal totalRevenue = (BigDecimal) row[5];

            String thumbnail = productRepository.findById(productId)
                    .map(Product::getImages)
                    .flatMap(images -> images.stream()
                            .filter(ProductImage::isThumbnail)
                            .map(ProductImage::getImageUrl)
                            .findFirst()
                            .or(() -> images.isEmpty() ? Optional.empty() : Optional.of(images.get(0).getImageUrl())))
                    .orElse(null);

            result.add(TopSellingProductResponse.builder()
                    .productId(productId)
                    .name(name)
                    .slug(slug)
                    .categoryName(categoryName)
                    .thumbnailUrl(thumbnail)
                    .totalSold(totalSold)
                    .totalRevenue(totalRevenue)
                    .build());
        }

        return result;
    }
}
