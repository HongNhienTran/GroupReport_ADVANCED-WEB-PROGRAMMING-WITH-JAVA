package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.VoucherRequest;
import com.sweetlab.backend.dto.response.VoucherQuote;
import com.sweetlab.backend.dto.response.VoucherResponse;
import java.math.BigDecimal;
import java.util.List;

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: Định nghĩa nghiệp vụ Voucher (kiểm tra mã giảm giá, tính tiền giảm & Admin CRUD).
 */
public interface VoucherService {
    VoucherQuote validate(String code, BigDecimal subtotal);

    /** Call once inside the order transaction, with a subtotal computed by the backend. */
    VoucherQuote redeemForCheckout(String code, BigDecimal serverSubtotal);

    List<VoucherResponse> list();
    VoucherResponse get(Long id);
    VoucherResponse create(VoucherRequest request);
    VoucherResponse update(Long id, VoucherRequest request);
    VoucherResponse setEnabled(Long id, boolean enabled);

    void disable(Long id);
}
