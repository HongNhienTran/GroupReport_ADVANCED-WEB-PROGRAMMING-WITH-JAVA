package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.response.*;
import com.sweetlab.backend.entity.Category;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.ProductImage;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.repository.*;
import com.sweetlab.backend.service.ReportService;
import lombok.RequiredArgsConstructor;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.Duration;
import java.time.LocalDate;
import java.time.LocalDateTime;
import java.util.*;

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Triển khai thống kê doanh thu, phân tích hiệu suất và bảng xếp hạng sản phẩm.
 */
@Service
@RequiredArgsConstructor
public class ReportServiceImpl implements ReportService {

    private final OrderRepository orderRepository;
    private final OrderItemRepository orderItemRepository;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final CategoryRepository categoryRepository;
    private final AccountRepository accountRepository;
    private final UserBehaviorLogRepository userBehaviorLogRepository;

    @Override
    @Transactional(readOnly = true)
    public ReportOverviewResponse getOverviewReport(LocalDateTime fromDate, LocalDateTime toDate) {
        BigDecimal totalRevenue = orderRepository.calculateTotalRevenue(fromDate, toDate);
        long totalOrders = orderRepository.count();
        long totalUsers = accountRepository.count();
        long totalProducts = productRepository.count();

        // 1. AOV (Giá trị đơn hàng trung bình) & Số đơn hàng hoàn tất trong kỳ
        long completedOrders = orderRepository.countCompletedOrders(fromDate, toDate);
        BigDecimal averageOrderValue = BigDecimal.ZERO;
        if (completedOrders > 0 && totalRevenue.compareTo(BigDecimal.ZERO) > 0) {
            averageOrderValue = totalRevenue.divide(BigDecimal.valueOf(completedOrders), 2, RoundingMode.HALF_UP);
        }

        // 2. Tỷ lệ tăng trưởng doanh thu so với kỳ trước liền kề (revenueGrowthPercent)
        Double revenueGrowthPercent = calculateRevenueGrowth(fromDate, toDate, totalRevenue);

        // 3. Thống kê số lượng đơn theo từng trạng thái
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

        // 4. Xu hướng doanh thu theo ngày (mặc định 30 ngày gần nhất nếu không chỉ định fromDate)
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

        // 5. Top 5 sản phẩm bán chạy nhất (theo số lượng bán)
        List<TopSellingProductResponse> topSellingProducts = mapTopProducts(
                orderItemRepository.findTopSellingProducts(fromDate, toDate, PageRequest.of(0, 5))
        );

        // 6. Top 5 sản phẩm theo doanh thu cao nhất
        List<TopSellingProductResponse> topRevenueProducts = mapTopProducts(
                orderItemRepository.findTopRevenueProducts(fromDate, toDate, PageRequest.of(0, 5))
        );

        // 7. Doanh thu theo danh mục (revenueByCategory)
        List<CategoryRevenueResponse> revenueByCategory = calculateRevenueByCategory(fromDate, toDate, totalRevenue);

        return ReportOverviewResponse.builder()
                .totalRevenue(totalRevenue)
                .averageOrderValue(averageOrderValue)
                .revenueGrowthPercent(revenueGrowthPercent)
                .totalOrders(totalOrders)
                .totalUsers(totalUsers)
                .totalProducts(totalProducts)
                .ordersByStatus(ordersByStatus)
                .revenueTrend(revenueTrend)
                .topSellingProducts(topSellingProducts)
                .topRevenueProducts(topRevenueProducts)
                .revenueByCategory(revenueByCategory)
                .build();
    }

    @Override
    @Transactional(readOnly = true)
    public List<TopSellingProductResponse> getTopSellingProducts(int limit) {
        return mapTopProducts(orderItemRepository.findTopSellingProducts(null, null, PageRequest.of(0, Math.max(1, limit))));
    }

    @Override
    @Transactional(readOnly = true)
    public PageResponse<ProductPerformanceResponse> getProductsPerformance(
            LocalDateTime fromDate,
            LocalDateTime toDate,
            String keyword,
            Long categoryId,
            String sortBy,
            String sortDir,
            Pageable pageable
    ) {
        // 1. Lấy danh sách sản phẩm cơ sở (có thể lọc theo category & keyword)
        List<Product> allProducts = productRepository.findAll();
        String kw = keyword != null ? keyword.trim().toLowerCase() : null;

        List<Product> filteredProducts = allProducts.stream()
                .filter(p -> {
                    if (categoryId != null && (p.getCategory() == null || !p.getCategory().getId().equals(categoryId))) {
                        return false;
                    }
                    if (kw != null && !kw.isEmpty()) {
                        boolean matchName = p.getName().toLowerCase().contains(kw);
                        boolean matchSlug = p.getSlug().toLowerCase().contains(kw);
                        boolean matchSku = p.getVariants().stream().anyMatch(v -> v.getSku().toLowerCase().contains(kw));
                        return matchName || matchSlug || matchSku;
                    }
                    return true;
                })
                .toList();

        // 2. Thống kê bán hàng theo sản phẩm trong khoảng thời gian
        List<Object[]> salesRows = orderItemRepository.findProductSalesSummaries(fromDate, toDate);
        Map<Long, long[]> salesMap = new HashMap<>(); // [0] = totalSold, [1] = revenue (scaled)
        Map<Long, BigDecimal> revenueMap = new HashMap<>();
        BigDecimal totalSalesRevenue = BigDecimal.ZERO;

        for (Object[] row : salesRows) {
            Long prodId = (Long) row[0];
            long sold = ((Number) row[1]).longValue();
            BigDecimal rev = (BigDecimal) row[2];
            salesMap.put(prodId, new long[]{sold});
            revenueMap.put(prodId, rev);
            totalSalesRevenue = totalSalesRevenue.add(rev);
        }

        // 3. Thống kê lượt xem (views) trong khoảng thời gian
        List<Object[]> viewRows = userBehaviorLogRepository.countViewsByProduct(fromDate, toDate);
        Map<Long, Long> viewsMap = new HashMap<>();
        for (Object[] row : viewRows) {
            Long prodId = (Long) row[0];
            long count = ((Number) row[1]).longValue();
            viewsMap.put(prodId, count);
        }

        // 4. Thống kê biến thể và tồn kho
        List<Object[]> variantRows = productVariantRepository.countAndStockByProductId();
        Map<Long, Integer> variantCountMap = new HashMap<>();
        Map<Long, Integer> stockMap = new HashMap<>();
        for (Object[] row : variantRows) {
            Long prodId = (Long) row[0];
            int vCount = ((Number) row[1]).intValue();
            int totalStock = ((Number) row[2]).intValue();
            variantCountMap.put(prodId, vCount);
            stockMap.put(prodId, totalStock);
        }

        // 5. Build danh sách kết quả ProductPerformanceResponse
        final BigDecimal totalRevForCalc = totalSalesRevenue;
        List<ProductPerformanceResponse> items = new ArrayList<>(filteredProducts.size());

        for (Product p : filteredProducts) {
            long totalSold = salesMap.containsKey(p.getId()) ? salesMap.get(p.getId())[0] : 0L;
            BigDecimal rev = revenueMap.getOrDefault(p.getId(), BigDecimal.ZERO);
            long views = viewsMap.getOrDefault(p.getId(), 0L);
            int vCount = variantCountMap.getOrDefault(p.getId(), p.getVariants() != null ? p.getVariants().size() : 0);
            int totalStock = stockMap.getOrDefault(p.getId(), 0);

            double revShare = 0.0;
            if (totalRevForCalc.compareTo(BigDecimal.ZERO) > 0 && rev.compareTo(BigDecimal.ZERO) > 0) {
                revShare = rev.multiply(BigDecimal.valueOf(100))
                        .divide(totalRevForCalc, 2, RoundingMode.HALF_UP)
                        .doubleValue();
            }

            double convRate = 0.0;
            if (views > 0 && totalSold > 0) {
                convRate = BigDecimal.valueOf(totalSold * 100.0 / views)
                        .setScale(2, RoundingMode.HALF_UP)
                        .doubleValue();
            }

            String thumbnail = p.getImages().stream()
                    .filter(ProductImage::isThumbnail)
                    .map(ProductImage::getImageUrl)
                    .findFirst()
                    .or(() -> p.getImages().isEmpty() ? Optional.empty() : Optional.of(p.getImages().get(0).getImageUrl()))
                    .orElse(null);

            items.add(ProductPerformanceResponse.builder()
                    .productId(p.getId())
                    .name(p.getName())
                    .slug(p.getSlug())
                    .categoryName(p.getCategory() != null ? p.getCategory().getName() : "")
                    .thumbnailUrl(thumbnail)
                    .variantCount(vCount)
                    .totalStock(totalStock)
                    .totalSold(totalSold)
                    .totalRevenue(rev)
                    .revenueSharePercent(revShare)
                    .viewCount(views)
                    .conversionRate(convRate)
                    .build());
        }

        // 6. Sắp xếp theo tiêu chí (revenue, sold, views, stock)
        Comparator<ProductPerformanceResponse> comparator;
        String field = sortBy != null ? sortBy.trim().toLowerCase() : "revenue";
        boolean ascending = "asc".equalsIgnoreCase(sortDir);

        switch (field) {
            case "sold" -> comparator = Comparator.comparing(ProductPerformanceResponse::getTotalSold);
            case "views" -> comparator = Comparator.comparing(ProductPerformanceResponse::getViewCount);
            case "stock" -> comparator = Comparator.comparing(ProductPerformanceResponse::getTotalStock);
            case "conversion" -> comparator = Comparator.comparing(ProductPerformanceResponse::getConversionRate);
            default -> comparator = Comparator.comparing(ProductPerformanceResponse::getTotalRevenue);
        }

        if (!ascending) {
            comparator = comparator.reversed();
        }
        // secondary sort: id
        comparator = comparator.thenComparing(ProductPerformanceResponse::getProductId);
        items.sort(comparator);

        // 7. Phân trang
        int totalElements = items.size();
        int page = pageable.getPageNumber();
        int size = pageable.getPageSize();
        int fromIndex = Math.min(page * size, totalElements);
        int toIndex = Math.min(fromIndex + size, totalElements);

        List<ProductPerformanceResponse> pagedContent = items.subList(fromIndex, toIndex);
        return PageResponse.from(new PageImpl<>(pagedContent, pageable, totalElements));
    }

    private Double calculateRevenueGrowth(LocalDateTime fromDate, LocalDateTime toDate, BigDecimal currentRevenue) {
        if (fromDate == null) {
            return null; // Không đủ cơ sở tính nếu là toàn thời gian
        }

        LocalDateTime effectiveToDate = toDate != null ? toDate : LocalDateTime.now();
        Duration duration = Duration.between(fromDate, effectiveToDate);
        long days = Math.max(1, duration.toDays());

        LocalDateTime prevStartDate = fromDate.minusDays(days);
        LocalDateTime prevEndDate = fromDate;

        BigDecimal prevRevenue = orderRepository.calculateTotalRevenue(prevStartDate, prevEndDate);

        if (prevRevenue.compareTo(BigDecimal.ZERO) == 0) {
            return currentRevenue.compareTo(BigDecimal.ZERO) > 0 ? 100.0 : 0.0;
        }

        BigDecimal diff = currentRevenue.subtract(prevRevenue);
        return diff.multiply(BigDecimal.valueOf(100))
                .divide(prevRevenue, 1, RoundingMode.HALF_UP)
                .doubleValue();
    }

    private List<CategoryRevenueResponse> calculateRevenueByCategory(
            LocalDateTime fromDate,
            LocalDateTime toDate,
            BigDecimal totalRevenue
    ) {
        List<Object[]> catRows = orderItemRepository.findRevenueByCategory(fromDate, toDate);
        List<CategoryRevenueResponse> result = new ArrayList<>();

        for (Object[] row : catRows) {
            Long categoryId = (Long) row[0];
            String categoryName = (String) row[1];
            BigDecimal rev = (BigDecimal) row[2];
            long totalSold = ((Number) row[3]).longValue();

            double pct = 0.0;
            if (totalRevenue != null && totalRevenue.compareTo(BigDecimal.ZERO) > 0 && rev.compareTo(BigDecimal.ZERO) > 0) {
                pct = rev.multiply(BigDecimal.valueOf(100))
                        .divide(totalRevenue, 1, RoundingMode.HALF_UP)
                        .doubleValue();
            }

            result.add(CategoryRevenueResponse.builder()
                    .categoryId(categoryId)
                    .categoryName(categoryName)
                    .revenue(rev)
                    .percentage(pct)
                    .totalSold(totalSold)
                    .build());
        }

        // Bổ sung các danh mục chưa phát sinh doanh thu với 0đ nếu cần
        Set<Long> recordedCatIds = new HashSet<>();
        for (CategoryRevenueResponse c : result) {
            recordedCatIds.add(c.getCategoryId());
        }
        for (Category cat : categoryRepository.findAll()) {
            if (!recordedCatIds.contains(cat.getId())) {
                result.add(CategoryRevenueResponse.builder()
                        .categoryId(cat.getId())
                        .categoryName(cat.getName())
                        .revenue(BigDecimal.ZERO)
                        .percentage(0.0)
                        .totalSold(0L)
                        .build());
            }
        }

        result.sort(Comparator.comparing(CategoryRevenueResponse::getRevenue).reversed());
        return result;
    }

    private List<TopSellingProductResponse> mapTopProducts(List<Object[]> rows) {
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
