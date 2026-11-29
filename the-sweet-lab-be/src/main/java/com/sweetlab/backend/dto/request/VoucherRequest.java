package com.sweetlab.backend.dto.request;

import com.sweetlab.backend.enums.DiscountType;
import io.swagger.v3.oas.annotations.media.Schema;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;

public record  VoucherRequest(
        @NotBlank @Size(max = 255) String code,
        @NotBlank @Size(max = 255) String title,
        @NotNull DiscountType discountType,
        @NotNull @Positive @Digits(integer = 13, fraction = 2) BigDecimal discountValue,
        @PositiveOrZero @Digits(integer = 13, fraction = 2) BigDecimal maxDiscountAmount,
        @PositiveOrZero @Digits(integer = 13, fraction = 2) BigDecimal minOrderAmount,
        @NotNull LocalDateTime startDate,
        @NotNull LocalDateTime endDate,
        @Schema(type = "integer", format = "int32")
        @NotNull @Positive @Max(Integer.MAX_VALUE) @Digits(integer = 10, fraction = 0) BigDecimal usageLimit,
        @NotNull Boolean enabled
) {}
