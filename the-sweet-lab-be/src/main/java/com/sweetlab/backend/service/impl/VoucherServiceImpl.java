package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.VoucherRequest;
import com.sweetlab.backend.dto.response.VoucherQuote;
import com.sweetlab.backend.dto.response.VoucherResponse;
import com.sweetlab.backend.entity.Voucher;
import com.sweetlab.backend.enums.DiscountType;
import com.sweetlab.backend.exception.AppException;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.repository.VoucherRepository;
import com.sweetlab.backend.service.VoucherService;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import lombok.RequiredArgsConstructor;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.dao.DataAccessException;
import org.springframework.data.domain.Sort;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Propagation;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.sql.SQLException;
import java.time.LocalDateTime;
import java.util.List;
import java.util.Locale;

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: Triển khai nghiệp vụ Voucher từ VoucherRepository.
 */
@Service
@RequiredArgsConstructor
public class VoucherServiceImpl implements VoucherService {

    private final VoucherRepository voucherRepository;
    private final EntityManager entityManager;

    @Override
    @Transactional(readOnly = true)
    public VoucherQuote validate(String code, BigDecimal subtotal) {
        Voucher voucher = voucherRepository.findByCode(normalize(code)).orElseThrow(this::notFound);
        return quote(voucher, subtotal);
    }

    @Override
    @Transactional(propagation = Propagation.MANDATORY)
    public VoucherQuote redeemForCheckout(String code, BigDecimal serverSubtotal) {
        Voucher voucher;
        try {
            voucher = voucherRepository.lockByCode(normalize(code)).orElseThrow(this::notFound);
        } catch (DataAccessException ex) {
            // A MariaDB snapshot can become stale before checkout acquires its row lock.
            if (ex.getMostSpecificCause() instanceof SQLException sql &&
                    (sql.getErrorCode() == 1020 || sql.getErrorCode() == 1205 || sql.getErrorCode() == 1213)) {
                throw new AppException(HttpStatus.CONFLICT, "Voucher vừa được cập nhật. Vui lòng thử lại giao dịch");
            }
            throw ex;
        }
        // Checkout may already have loaded the entity before another order consumed the last use.
        entityManager.refresh(voucher, LockModeType.PESSIMISTIC_WRITE);
        VoucherQuote result = quote(voucher, serverSubtotal);
        voucher.setUsedCount(voucher.getUsedCount() + 1);
        return result;
    }

    private VoucherQuote quote(Voucher v, BigDecimal subtotal) {
        if (subtotal == null || subtotal.signum() < 0 || subtotal.scale() > 2) {
            throw new BadRequestException("Giá trị đơn hàng không hợp lệ");
        }
        switch (v.statusAt(LocalDateTime.now())) {
            case DISABLED -> throw new BadRequestException("Voucher đã bị vô hiệu hóa");
            case UPCOMING -> throw new BadRequestException("Voucher chưa bắt đầu");
            case EXPIRED -> throw new BadRequestException("Voucher đã hết hạn");
            case EXHAUSTED -> throw new BadRequestException("Voucher đã hết lượt sử dụng");
            case ACTIVE -> { }
        }
        if (v.getMinOrderAmount() != null && subtotal.compareTo(v.getMinOrderAmount()) < 0) {
            throw new BadRequestException("Đơn hàng chưa đạt giá trị tối thiểu");
        }
        BigDecimal discount = v.getDiscountValue();
        if (v.getDiscountType() == DiscountType.PERCENTAGE) {
            discount = subtotal.multiply(discount).movePointLeft(2);
            if (v.getMaxDiscountAmount() != null) discount = discount.min(v.getMaxDiscountAmount());
        }
        discount = discount.min(subtotal).setScale(2, RoundingMode.HALF_UP);
        return new VoucherQuote(v.getId(), v.getCode(), subtotal, discount, subtotal.subtract(discount));
    }

    @Override
    @Transactional(readOnly = true)
    public List<VoucherResponse> list() {
        LocalDateTime now = LocalDateTime.now();
        return voucherRepository.findAll(Sort.by(Sort.Direction.DESC, "id")).stream()
                .map(v -> VoucherResponse.from(v, now)).toList();
    }

    @Override
    @Transactional(readOnly = true)
    public VoucherResponse get(Long id) {
        return VoucherResponse.from(voucherRepository.findById(id).orElseThrow(this::notFound), LocalDateTime.now());
    }

    @Override
    @Transactional
    public VoucherResponse create(VoucherRequest request) {
        return save(new Voucher(), request);
    }

    @Override
    @Transactional
    public VoucherResponse update(Long id, VoucherRequest request) {
        return save(voucherRepository.lockById(id).orElseThrow(this::notFound), request);
    }

    @Override
    @Transactional
    public void disable(Long id) {
        voucherRepository.lockById(id).orElseThrow(this::notFound).setEnabled(false);
    }

    @Override
    @Transactional
    public VoucherResponse setEnabled(Long id, boolean enabled) {
        Voucher v = voucherRepository.lockById(id).orElseThrow(this::notFound);
        v.setEnabled(enabled);
        return VoucherResponse.from(voucherRepository.saveAndFlush(v), LocalDateTime.now());
    }

    private VoucherResponse save(Voucher v, VoucherRequest r) {
        if (!r.endDate().isAfter(r.startDate())) throw new BadRequestException("Ngày kết thúc phải sau ngày bắt đầu");
        int usageLimit = r.usageLimit().intValueExact();
        if (usageLimit < v.getUsedCount()) throw new BadRequestException("Giới hạn thấp hơn số lượt đã dùng");
        if (r.discountType() == DiscountType.PERCENTAGE && r.discountValue().compareTo(BigDecimal.valueOf(100)) > 0) {
            throw new BadRequestException("Mức giảm phần trăm phải nằm trong khoảng (0, 100]");
        }
        if (r.discountType() == DiscountType.FIXED_AMOUNT && r.maxDiscountAmount() != null) {
            throw new BadRequestException("Giảm tối đa chỉ áp dụng cho voucher phần trăm");
        }
        v.setCode(normalize(r.code()));
        v.setTitle(r.title().strip());
        v.setDiscountType(r.discountType());
        v.setDiscountValue(r.discountValue());
        v.setMaxDiscountAmount(r.maxDiscountAmount());
        v.setMinOrderAmount(r.minOrderAmount());
        v.setStartDate(r.startDate());
        v.setEndDate(r.endDate());
        v.setUsageLimit(usageLimit);
        v.setEnabled(r.enabled());
        try {
            return VoucherResponse.from(voucherRepository.saveAndFlush(v), LocalDateTime.now());
        } catch (DataIntegrityViolationException ex) {
            if (ex.getMostSpecificCause() instanceof SQLException sql && sql.getErrorCode() == 1062) {
                throw new AppException(HttpStatus.CONFLICT, "Mã voucher đã tồn tại");
            }
            throw ex;
        }
    }

    private String normalize(String code) {
        if (code == null || code.isBlank()) throw new BadRequestException("Vui lòng nhập mã voucher");
        String normalized = code.strip().toUpperCase(Locale.ROOT);
        if (normalized.length() > 255) throw new BadRequestException("Mã voucher quá dài");
        return normalized;
    }

    private ResourceNotFoundException notFound() {
        return new ResourceNotFoundException("Không tìm thấy voucher");
    }
}
