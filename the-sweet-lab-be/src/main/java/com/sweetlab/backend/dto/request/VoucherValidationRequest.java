
package com.sweetlab.backend.dto.request;

import com.fasterxml.jackson.annotation.JsonAlias;
import jakarta.validation.constraints.*;
import java.math.BigDecimal;

public record VoucherValidationRequest(

        @NotBlank
        @Size(max = 255)
        String code,

        @JsonAlias("orderAmount")
        @NotNull
        @PositiveOrZero
        @Digits(integer = 13, fraction = 2)
        BigDecimal subtotal

) {}
