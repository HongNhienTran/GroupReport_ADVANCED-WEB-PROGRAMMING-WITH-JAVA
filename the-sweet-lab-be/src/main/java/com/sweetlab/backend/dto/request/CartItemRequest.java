package com.sweetlab.backend.dto.request;

import jakarta.validation.constraints.Min;
import lombok.Getter;
import lombok.Setter;

@Getter
@Setter
public class CartItemRequest {

    private String guestSessionId;

    private Long variantId;

    @Min(1)
    private Long saleId;

    private Long productId;

    @Min(value = 1, message = "Quantity must be at least 1")
    private int quantity = 1;
}
