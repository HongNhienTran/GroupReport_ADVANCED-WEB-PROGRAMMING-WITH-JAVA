package com.sweetlab.backend.dto.response;

import com.sweetlab.backend.entity.Voucher;
import com.sweetlab.backend.enums.DiscountType;
import com.sweetlab.backend.enums.VoucherStatus;
import java.math.BigDecimal;
import java.time.LocalDateTime;

public record VoucherResponse(Long id, String code, String title, DiscountType discountType,
                              BigDecimal discountValue, BigDecimal maxDiscountAmount, BigDecimal minOrderAmount,
                              LocalDateTime startDate, LocalDateTime endDate, int usageLimit, int usedCount,
                              boolean enabled, VoucherStatus status) {
    public static VoucherResponse from(Voucher v, LocalDateTime now) {
        return new VoucherResponse(v.getId(), v.getCode(), v.getTitle(), v.getDiscountType(), v.getDiscountValue(),
                v.getMaxDiscountAmount(), v.getMinOrderAmount(), v.getStartDate(), v.getEndDate(),
                v.getUsageLimit(), v.getUsedCount(), v.isEnabled(), v.statusAt(now));
    }
}
