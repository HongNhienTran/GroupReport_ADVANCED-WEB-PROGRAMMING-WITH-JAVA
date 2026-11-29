package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.FlashSaleRequest;
import com.sweetlab.backend.dto.response.FlashSaleResponse;
import com.sweetlab.backend.dto.response.FlashSaleQuote;
import java.math.BigDecimal;
import java.util.List;
import java.util.Collection;
import java.util.Map;

public interface FlashSaleService {
    List<FlashSaleResponse> active();
    List<FlashSaleResponse.Item> activeItems(Long saleId);
    Map<Long, FlashSaleQuote> cartQuotes(Collection<Long> variantIds);
    List<FlashSaleResponse> list();
    FlashSaleResponse get(Long id);
    FlashSaleResponse create(FlashSaleRequest request);
    FlashSaleResponse update(Long id, FlashSaleRequest request);
    void cancel(Long id);
    FlashSaleResponse reactivate(Long id);

    /** Reserve units and return their unit price inside the caller's order transaction, before deducting stock. */
    BigDecimal claimForCheckout(Long saleId, Long variantId, int quantity);
}
