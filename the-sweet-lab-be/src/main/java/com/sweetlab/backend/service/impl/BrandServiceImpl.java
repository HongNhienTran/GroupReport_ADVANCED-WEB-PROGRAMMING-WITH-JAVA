package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.BrandRequest;
import com.sweetlab.backend.dto.response.BrandDetailAnalyticsResponse;
import com.sweetlab.backend.dto.response.BrandPerformanceResponse;
import com.sweetlab.backend.dto.response.BrandResponse;
import com.sweetlab.backend.dto.response.ProductPerformanceResponse;
import com.sweetlab.backend.entity.Brand;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.ProductImage;
import com.sweetlab.backend.enums.ProductStatus;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.mapper.BrandMapper;
import com.sweetlab.backend.repository.*;
import com.sweetlab.backend.service.BrandService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.util.*;

@Service
@RequiredArgsConstructor
public class BrandServiceImpl implements BrandService {

    private final BrandRepository brandRepository;
    private final BrandMapper brandMapper;
    private final ProductRepository productRepository;
    private final ProductVariantRepository productVariantRepository;
    private final OrderItemRepository orderItemRepository;
    private final OrderRepository orderRepository;
    private final UserBehaviorLogRepository userBehaviorLogRepository;

    @Override
    @Transactional(readOnly = true)
    public List<BrandResponse> getAll() {
        return brandRepository.findAll().stream()
                .map(brandMapper::toResponse)
                .toList();
    }

    @Override
    @Transactional(readOnly = true)
    public BrandResponse getById(Long id) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found with id: " + id));
        return brandMapper.toResponse(brand);
    }

    @Override
    @Transactional(readOnly = true)
    public BrandResponse getBySlug(String slug) {
        Brand brand = brandRepository.findBySlug(slug)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found with slug: " + slug));
        return brandMapper.toResponse(brand);
    }

    @Override
    @Transactional
    public BrandResponse create(BrandRequest request) {
        String slug = request.getSlug().trim().toLowerCase();
        if (brandRepository.existsBySlug(slug)) {
            throw new BadRequestException("Brand slug already exists: " + slug);
        }
        Brand saved = brandRepository.save(brandMapper.toEntity(request));
        return brandMapper.toResponse(saved);
    }

    @Override
    @Transactional
    public BrandResponse update(Long id, BrandRequest request) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found with id: " + id));

        String newSlug = request.getSlug().trim().toLowerCase();
        if (!brand.getSlug().equals(newSlug) && brandRepository.existsBySlug(newSlug)) {
            throw new BadRequestException("Brand slug already exists: " + newSlug);
        }

        brandMapper.updateEntity(brand, request);
        return brandMapper.toResponse(brandRepository.save(brand));
    }

    @Override
    @Transactional
    public void delete(Long id) {
        if (!brandRepository.existsById(id)) {
            throw new ResourceNotFoundException("Brand not found with id: " + id);
        }
        brandRepository.deleteById(id);
    }

    @Override
    @Transactional(readOnly = true)
    public List<BrandPerformanceResponse> getAllBrandPerformance(LocalDateTime fromDate, LocalDateTime toDate) {
        List<Brand> brands = brandRepository.findAll();
        List<Product> products = productRepository.findAll();

        // 1. Map số sản phẩm, active, inactive, tồn kho theo Brand
        Map<Long, Integer> totalProdMap = new HashMap<>();
        Map<Long, Integer> activeProdMap = new HashMap<>();
        Map<Long, Integer> inactiveProdMap = new HashMap<>();
        Map<Long, Integer> stockMap = new HashMap<>();

        // Lấy tồn kho theo sản phẩm
        List<Object[]> variantRows = productVariantRepository.countAndStockByProductId();
        Map<Long, Integer> prodStockMap = new HashMap<>();
        for (Object[] r : variantRows) {
            prodStockMap.put((Long) r[0], ((Number) r[2]).intValue());
        }

        for (Product p : products) {
            if (p.getBrand() != null) {
                Long brandId = p.getBrand().getId();
                totalProdMap.put(brandId, totalProdMap.getOrDefault(brandId, 0) + 1);
                if (p.getStatus() == ProductStatus.ACTIVE) {
                    activeProdMap.put(brandId, activeProdMap.getOrDefault(brandId, 0) + 1);
                } else if (p.getStatus() == ProductStatus.INACTIVE) {
                    inactiveProdMap.put(brandId, inactiveProdMap.getOrDefault(brandId, 0) + 1);
                }
                stockMap.put(brandId, stockMap.getOrDefault(brandId, 0) + prodStockMap.getOrDefault(p.getId(), 0));
            }
        }

        // 2. Map doanh thu và số lượng bán theo Brand
        List<Object[]> salesRows = orderItemRepository.findSalesByBrand(fromDate, toDate);
        Map<Long, Long> soldMap = new HashMap<>();
        Map<Long, BigDecimal> revMap = new HashMap<>();
        BigDecimal totalAllRevenue = BigDecimal.ZERO;

        for (Object[] r : salesRows) {
            Long bId = (Long) r[0];
            long sold = ((Number) r[1]).longValue();
            BigDecimal rev = (BigDecimal) r[2];
            soldMap.put(bId, sold);
            revMap.put(bId, rev);
            totalAllRevenue = totalAllRevenue.add(rev);
        }

        final BigDecimal finalTotalRevenue = totalAllRevenue;
        List<BrandPerformanceResponse> result = new ArrayList<>();

        for (Brand b : brands) {
            long totalSold = soldMap.getOrDefault(b.getId(), 0L);
            BigDecimal rev = revMap.getOrDefault(b.getId(), BigDecimal.ZERO);

            double revShare = 0.0;
            if (finalTotalRevenue.compareTo(BigDecimal.ZERO) > 0 && rev.compareTo(BigDecimal.ZERO) > 0) {
                revShare = rev.multiply(BigDecimal.valueOf(100))
                        .divide(finalTotalRevenue, 1, RoundingMode.HALF_UP)
                        .doubleValue();
            }

            result.add(BrandPerformanceResponse.builder()
                    .id(b.getId())
                    .name(b.getName())
                    .slug(b.getSlug())
                    .logoUrl(b.getLogoUrl())
                    .country(b.getCountry())
                    .totalProducts(totalProdMap.getOrDefault(b.getId(), 0))
                    .activeProducts(activeProdMap.getOrDefault(b.getId(), 0))
                    .inactiveProducts(inactiveProdMap.getOrDefault(b.getId(), 0))
                    .totalStock(stockMap.getOrDefault(b.getId(), 0))
                    .totalSold(totalSold)
                    .totalRevenue(rev)
                    .revenueSharePercent(revShare)
                    .build());
        }

        // Sắp xếp mặc định theo doanh thu giảm dần
        result.sort(Comparator.comparing(BrandPerformanceResponse::getTotalRevenue).reversed()
                .thenComparing(BrandPerformanceResponse::getTotalSold).reversed());
        return result;
    }

    @Override
    @Transactional(readOnly = true)
    public BrandDetailAnalyticsResponse getBrandDetailAnalytics(Long id, LocalDateTime fromDate, LocalDateTime toDate) {
        Brand brand = brandRepository.findById(id)
                .orElseThrow(() -> new ResourceNotFoundException("Brand not found with id: " + id));

        List<Product> brandProducts = productRepository.findAll().stream()
                .filter(p -> p.getBrand() != null && p.getBrand().getId().equals(id))
                .toList();

        // 1. Bán hàng theo sản phẩm
        List<Object[]> salesRows = orderItemRepository.findProductSalesSummaries(fromDate, toDate);
        Map<Long, Long> prodSoldMap = new HashMap<>();
        Map<Long, BigDecimal> prodRevMap = new HashMap<>();
        BigDecimal brandTotalRevenue = BigDecimal.ZERO;
        long brandTotalSold = 0;

        for (Object[] r : salesRows) {
            Long prodId = (Long) r[0];
            long sold = ((Number) r[1]).longValue();
            BigDecimal rev = (BigDecimal) r[2];
            prodSoldMap.put(prodId, sold);
            prodRevMap.put(prodId, rev);
        }

        // 2. Lượt xem theo sản phẩm
        List<Object[]> viewRows = userBehaviorLogRepository.countViewsByProduct(fromDate, toDate);
        Map<Long, Long> prodViewMap = new HashMap<>();
        for (Object[] r : viewRows) {
            prodViewMap.put((Long) r[0], ((Number) r[1]).longValue());
        }

        // 3. Biến thể và tồn kho theo sản phẩm
        List<Object[]> variantRows = productVariantRepository.countAndStockByProductId();
        Map<Long, Integer> prodVariantCountMap = new HashMap<>();
        Map<Long, Integer> prodStockMap = new HashMap<>();
        for (Object[] r : variantRows) {
            prodVariantCountMap.put((Long) r[0], ((Number) r[1]).intValue());
            prodStockMap.put((Long) r[0], ((Number) r[2]).intValue());
        }

        // Tính tổng doanh thu toàn sàn để tính % đóng góp của Brand
        BigDecimal totalFloorRevenue = orderRepository.calculateTotalRevenue(fromDate, toDate);

        int brandTotalStock = 0;
        List<ProductPerformanceResponse> productList = new ArrayList<>();

        for (Product p : brandProducts) {
            long sold = prodSoldMap.getOrDefault(p.getId(), 0L);
            BigDecimal rev = prodRevMap.getOrDefault(p.getId(), BigDecimal.ZERO);
            long views = prodViewMap.getOrDefault(p.getId(), 0L);
            int vCount = prodVariantCountMap.getOrDefault(p.getId(), p.getVariants() != null ? p.getVariants().size() : 0);
            int stock = prodStockMap.getOrDefault(p.getId(), 0);

            brandTotalRevenue = brandTotalRevenue.add(rev);
            brandTotalSold += sold;
            brandTotalStock += stock;

            double convRate = views > 0 && sold > 0
                    ? BigDecimal.valueOf(sold * 100.0 / views).setScale(2, RoundingMode.HALF_UP).doubleValue()
                    : 0.0;

            String thumbnail = p.getImages().stream()
                    .filter(ProductImage::isThumbnail)
                    .map(ProductImage::getImageUrl)
                    .findFirst()
                    .or(() -> p.getImages().isEmpty() ? Optional.empty() : Optional.of(p.getImages().get(0).getImageUrl()))
                    .orElse(null);

            productList.add(ProductPerformanceResponse.builder()
                    .productId(p.getId())
                    .name(p.getName())
                    .slug(p.getSlug())
                    .categoryName(p.getCategory() != null ? p.getCategory().getName() : "")
                    .thumbnailUrl(thumbnail)
                    .variantCount(vCount)
                    .totalStock(stock)
                    .totalSold(sold)
                    .totalRevenue(rev)
                    .revenueSharePercent(0.0) // sẽ cập nhật phía dưới
                    .viewCount(views)
                    .conversionRate(convRate)
                    .build());
        }

        // Tính % đóng góp của từng sản phẩm trong doanh thu của Brand
        List<ProductPerformanceResponse> finalProductList = new ArrayList<>();
        for (ProductPerformanceResponse pr : productList) {
            double share = 0.0;
            if (brandTotalRevenue.compareTo(BigDecimal.ZERO) > 0 && pr.getTotalRevenue().compareTo(BigDecimal.ZERO) > 0) {
                share = pr.getTotalRevenue().multiply(BigDecimal.valueOf(100))
                        .divide(brandTotalRevenue, 1, RoundingMode.HALF_UP)
                        .doubleValue();
            }
            finalProductList.add(pr.toBuilder().revenueSharePercent(share).build());
        }
        finalProductList.sort(Comparator.comparing(ProductPerformanceResponse::getTotalRevenue).reversed());

        double brandRevenueShare = 0.0;
        if (totalFloorRevenue.compareTo(BigDecimal.ZERO) > 0 && brandTotalRevenue.compareTo(BigDecimal.ZERO) > 0) {
            brandRevenueShare = brandTotalRevenue.multiply(BigDecimal.valueOf(100))
                    .divide(totalFloorRevenue, 1, RoundingMode.HALF_UP)
                    .doubleValue();
        }

        return BrandDetailAnalyticsResponse.builder()
                .id(brand.getId())
                .name(brand.getName())
                .slug(brand.getSlug())
                .logoUrl(brand.getLogoUrl())
                .country(brand.getCountry())
                .totalProducts(brandProducts.size())
                .totalStock(brandTotalStock)
                .totalSold(brandTotalSold)
                .totalRevenue(brandTotalRevenue)
                .revenueSharePercent(brandRevenueShare)
                .products(finalProductList)
                .build();
    }
}
