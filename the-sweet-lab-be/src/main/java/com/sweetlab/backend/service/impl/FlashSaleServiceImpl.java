package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.FlashSaleRequest;
import com.sweetlab.backend.dto.response.FlashSaleResponse;
import com.sweetlab.backend.dto.response.FlashSaleQuote;
import com.sweetlab.backend.entity.*;
import com.sweetlab.backend.enums.FlashSaleStatus;
import com.sweetlab.backend.enums.ProductStatus;
import com.sweetlab.backend.exception.AppException;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.repository.FlashSaleItemRepository;
import com.sweetlab.backend.repository.FlashSaleRepository;
import com.sweetlab.backend.service.FlashSaleService;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DataAccessException;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.*;

import java.math.BigDecimal;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.temporal.ChronoUnit;
import java.util.*;
import java.util.function.Function;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class FlashSaleServiceImpl implements FlashSaleService {
    private final FlashSaleRepository sales;
    private final FlashSaleItemRepository items;

    static FlashSaleStatus status(FlashSaleStatus stored, LocalDateTime start, LocalDateTime end, LocalDateTime now) {
        if (stored == FlashSaleStatus.CANCELLED || stored == FlashSaleStatus.ENDED) return stored;
        if (now.isBefore(start)) return FlashSaleStatus.UPCOMING;
        return now.isBefore(end) ? FlashSaleStatus.ACTIVE : FlashSaleStatus.ENDED;
    }

    private FlashSaleStatus status(FlashSale sale, LocalDateTime now) {
        return status(sale.getStatus(), sale.getStartTime(), sale.getEndTime(), now);
    }

    static boolean validPrice(BigDecimal price, BigDecimal regularPrice) {
        return price.signum() > 0 && price.compareTo(regularPrice) < 0;
    }

    @Override
    public List<FlashSaleResponse> active() {
        LocalDateTime now = LocalDateTime.now();
        return sales.findActive(now).stream().map(s -> response(s, now, true)).toList();
    }

    @Override
    public List<FlashSaleResponse.Item> activeItems(Long id) {
        FlashSale sale = find(id);
        LocalDateTime now = LocalDateTime.now();
        if (status(sale, now) != FlashSaleStatus.ACTIVE) throw missing();
        return response(sale, now, true).items();
    }

    @Override
    public Map<Long, FlashSaleQuote> cartQuotes(Collection<Long> variantIds) {
        if (variantIds.isEmpty()) return Map.of();
        return items.findCartQuotes(variantIds, LocalDateTime.now()).stream()
                .collect(Collectors.toMap(FlashSaleQuote::variantId, Function.identity()));
    }

    @Override
    public List<FlashSaleResponse> list() {
        LocalDateTime now = LocalDateTime.now();
        return sales.findAll(Sort.by(Sort.Direction.DESC, "startTime", "id")).stream()
                .map(s -> response(s, now, false)).toList();
    }

    @Override
    public FlashSaleResponse get(Long id) {
        return response(find(id), LocalDateTime.now(), false);
    }

    @Override
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public FlashSaleResponse create(FlashSaleRequest request) {
        return save(new FlashSale(), request);
    }

    @Override
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public FlashSaleResponse update(Long id, FlashSaleRequest request) {
        FlashSale sale = sales.lockSale(id).orElseThrow(this::missing);
        FlashSaleStatus current = status(sale, LocalDateTime.now());
        if (current == FlashSaleStatus.ENDED)
            throw new BadRequestException("Không thể chỉnh sửa chương trình đã kết thúc");
        return save(sale, request);
    }

    @Override
    @Transactional
    public void cancel(Long id) {
        FlashSale sale = sales.lockSale(id).orElseThrow(this::missing);
        if (status(sale, LocalDateTime.now()) == FlashSaleStatus.ENDED)
            throw new BadRequestException("Không thể vô hiệu hóa chương trình đã kết thúc");
        sale.setStatus(FlashSaleStatus.CANCELLED);
    }

    @Override
    @Transactional(isolation = Isolation.READ_COMMITTED)
    public FlashSaleResponse reactivate(Long id) {
        FlashSale sale = sales.lockSale(id).orElseThrow(this::missing);
        if (sale.getStatus() != FlashSaleStatus.CANCELLED)
            throw new BadRequestException("Chỉ có thể kích hoạt lại chương trình đã vô hiệu hóa");
        LocalDateTime start = sale.getStartTime();
        LocalDateTime end = sale.getEndTime();
        validateWindow(start, end);
        requireFutureEnd(end, LocalDateTime.now());
        Set<Long> ids = sale.getItems().stream().map(i -> i.getId().getProductVariantId())
                .collect(Collectors.toCollection(TreeSet::new));
        if (ids.isEmpty()) throw new BadRequestException("Chương trình cần ít nhất một biến thể");

        var variants = lockVariants(ids);
        requireNoOverlap(ids, id, start, end);
        boolean hasRemaining = false;
        for (FlashSaleItem item : sale.getItems()) {
            var variant = variants.get(item.getId().getProductVariantId());
            validateOffer(variant, item.getFlashSalePrice(), item.getQuantityLimit(), item.getSoldQuantity());
            if (item.getQuantityLimit() > item.getSoldQuantity()) hasRemaining = true;
        }
        if (!hasRemaining) throw new BadRequestException("Chương trình đã hết suất ở tất cả biến thể");

        LocalDateTime now = LocalDateTime.now();
        requireFutureEnd(end, now);
        sale.setStatus(status(FlashSaleStatus.UPCOMING, start, end, now));
        return response(sale, now, false);
    }

    private void validateWindow(LocalDateTime start, LocalDateTime end) {
        if (!end.isAfter(start)) throw new BadRequestException("Thời điểm kết thúc phải sau thời điểm bắt đầu");
    }

    private void requireFutureEnd(LocalDateTime end, LocalDateTime now) {
        if (!end.isAfter(now)) throw new BadRequestException("Chương trình đã hết hạn. Thời điểm kết thúc phải ở tương lai");
    }

    private Map<Long, ProductVariant> lockVariants(Set<Long> ids) {
        // Serialize scheduling decisions for the same variant, including when no active sale exists yet.
        var variants = sales.lockVariants(ids).stream().collect(Collectors.toMap(ProductVariant::getId, Function.identity()));
        if (variants.size() != ids.size()) throw new ResourceNotFoundException("Không tìm thấy biến thể");
        return variants;
    }

    private void requireNoOverlap(Set<Long> ids, Long saleId, LocalDateTime start, LocalDateTime end) {
        if (items.countOverlaps(ids, saleId, start, end) > 0)
            throw new AppException(HttpStatus.CONFLICT, "Biến thể đã có Flash Sale trùng khung giờ");
    }

    private void validateOffer(ProductVariant variant, BigDecimal price, int limit, int sold) {
        if (!variant.isActive() || variant.getProduct().getStatus() != ProductStatus.ACTIVE)
            throw new BadRequestException("Sản phẩm hoặc biến thể đang ngừng bán");
        if (!validPrice(price, variant.getPrice()))
            throw new BadRequestException("Giá Flash Sale phải dương và nhỏ hơn giá bán thường của biến thể");
        if (limit < 1 || limit < sold || limit - sold > variant.getStockQuantity())
            throw new BadRequestException("Hạn mức phải đủ cho số đã bán và phần còn lại không vượt tồn kho");
    }

    private FlashSaleResponse save(FlashSale sale, FlashSaleRequest request) {
        LocalDateTime start = request.startTime().truncatedTo(ChronoUnit.MICROS);
        LocalDateTime end = request.endTime().truncatedTo(ChronoUnit.MICROS);
        boolean cancelled = sale.getStatus() == FlashSaleStatus.CANCELLED;
        validateWindow(start, end);
        if (!cancelled) requireFutureEnd(end, LocalDateTime.now());

        Set<Long> ids = new TreeSet<>();
        for (var item : request.items()) {
            if (!ids.add(item.variantId())) throw new BadRequestException("Biến thể bị trùng trong chương trình");
        }
        var variants = lockVariants(ids);
        if (!cancelled) requireNoOverlap(ids, sale.getId(), start, end);

        var existing = sale.getItems().stream().collect(Collectors.toMap(i -> i.getId().getProductVariantId(), Function.identity()));
        for (var old : existing.values()) {
            if (!ids.contains(old.getId().getProductVariantId()) && old.getSoldQuantity() > 0)
                throw new BadRequestException("Không thể xóa biến thể đã bán trong chương trình");
        }

        sale.setTitle(request.title().strip());
        sale.setStartTime(start);
        sale.setEndTime(end);
        if (!cancelled) sale.setStatus(status(FlashSaleStatus.UPCOMING, start, end, LocalDateTime.now()));
        if (sale.getId() == null) sales.save(sale);
        sale.getItems().removeIf(i -> !ids.contains(i.getId().getProductVariantId()));

        for (int index = 0; index < request.items().size(); index++) {
            var input = request.items().get(index);
            ProductVariant variant = variants.get(input.variantId());
            FlashSaleItem item = existing.get(input.variantId());
            int sold = item == null ? 0 : item.getSoldQuantity();
            int limit = input.quantityLimit().intValueExact();
            validateOffer(variant, input.flashSalePrice(), limit, sold);
            if (item == null) {
                item = FlashSaleItem.builder().id(new FlashSaleItemId(sale.getId(), variant.getId()))
                        .flashSale(sale).productVariant(variant).build();
                sale.getItems().add(item);
            }
            item.setFlashSalePrice(input.flashSalePrice());
            item.setQuantityLimit(limit);
            item.setDisplayOrder(index);
        }
        return response(sale, LocalDateTime.now(), false);
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY, readOnly = false)
    public BigDecimal claimForCheckout(Long saleId, Long variantId, int quantity) {
        if (quantity <= 0) throw new BadRequestException("Số lượng phải dương");
        try {
            var offer = items.lockOffer(saleId, variantId).orElseThrow(this::missing);
            if (status(FlashSaleStatus.valueOf(offer.getStatus()), offer.getStartTime(), offer.getEndTime(),
                    LocalDateTime.now()) != FlashSaleStatus.ACTIVE || offer.getVariantActive() != 1
                    || !ProductStatus.ACTIVE.name().equals(offer.getProductStatus())
                    || !validPrice(offer.getSalePrice(), offer.getRegularPrice()))
                throw new BadRequestException("Ưu đãi không còn hiệu lực");
            if (quantity > offer.getRemaining() || items.claim(saleId, variantId, quantity) != 1)
                throw new BadRequestException("Không đủ số lượng Flash Sale");
            return offer.getSalePrice();
        } catch (DataAccessException ex) {
            if (ex.getMostSpecificCause() instanceof SQLException sql &&
                    (sql.getErrorCode() == 1020 || sql.getErrorCode() == 1205 || sql.getErrorCode() == 1213))
                throw new AppException(HttpStatus.CONFLICT, "Ưu đãi vừa thay đổi. Vui lòng thử lại giao dịch");
            throw ex;
        }
    }

    private FlashSaleResponse response(FlashSale sale, LocalDateTime now, boolean availableOnly) {
        var result = sale.getItems().stream().sorted(Comparator.comparingInt(FlashSaleItem::getDisplayOrder))
                .map(this::itemResponse).filter(i -> !availableOnly || i.remaining() > 0).toList();
        return new FlashSaleResponse(sale.getId(), sale.getTitle(), sale.getStartTime(), sale.getEndTime(),
                sale.getEndTime().atZone(ZoneId.systemDefault()).toInstant(), status(sale, now), result);
    }

    private FlashSaleResponse.Item itemResponse(FlashSaleItem item) {
        ProductVariant v = item.getProductVariant();
        Product p = v.getProduct();
        String image = p.getImages().stream().min(Comparator.comparing(ProductImage::isThumbnail).reversed()
                .thenComparingInt(ProductImage::getDisplayOrder)).map(ProductImage::getImageUrl).orElse(null);
        int remaining = Math.max(0, Math.min(v.getStockQuantity(), item.getQuantityLimit() - item.getSoldQuantity()));
        if (!v.isActive() || p.getStatus() != ProductStatus.ACTIVE || !validPrice(item.getFlashSalePrice(), v.getPrice()))
            remaining = 0;
        return new FlashSaleResponse.Item(p.getId(), p.getName(), p.getSlug(), image, v.getId(), v.getName(),
                v.getSku(), v.getPrice(), item.getFlashSalePrice(), item.getQuantityLimit(), item.getSoldQuantity(), remaining);
    }

    private FlashSale find(Long id) {
        return sales.findById(id).orElseThrow(this::missing);
    }

    private ResourceNotFoundException missing() {
        return new ResourceNotFoundException("Không tìm thấy Flash Sale phù hợp");
    }
}
