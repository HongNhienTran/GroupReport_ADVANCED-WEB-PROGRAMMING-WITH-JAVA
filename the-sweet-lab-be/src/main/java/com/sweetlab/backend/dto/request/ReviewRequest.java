package com.sweetlab.backend.dto.request;

import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record ReviewRequest(
        @NotNull @Positive Long orderId,
        @NotNull @Min(1) @Max(5) @Digits(integer = 1, fraction = 0, message = "Điểm phải là số nguyên từ 1 đến 5") BigDecimal rating,
        String comment) {}
