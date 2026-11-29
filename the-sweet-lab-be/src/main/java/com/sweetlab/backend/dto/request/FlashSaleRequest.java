package com.sweetlab.backend.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;
import java.time.LocalDateTime;
import java.util.List;

public record FlashSaleRequest(@NotBlank @Size(max = 255) String title,
                               @NotNull LocalDateTime startTime, @NotNull LocalDateTime endTime,
                               @NotEmpty List<@NotNull @Valid Item> items) {
    public record Item(@NotNull @Positive Long variantId,
                       @NotNull @Positive @Digits(integer = 13, fraction = 2) BigDecimal flashSalePrice,
                       @NotNull @Positive @Digits(integer = 10, fraction = 0) @Max(Integer.MAX_VALUE) BigDecimal quantityLimit) {}
}
