package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.VoucherRequest;
import com.sweetlab.backend.dto.request.VoucherValidationRequest;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.VoucherQuote;
import com.sweetlab.backend.dto.response.VoucherResponse;
import jakarta.validation.Valid;
import com.sweetlab.backend.service.VoucherService;
import io.swagger.v3.oas.annotations.tags.Tag;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import java.util.List;

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: API kiểm tra voucher (/api/v1/vouchers/**) và Admin CRUD (/api/v1/admin/vouchers).
 */
@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "Voucher", description = "Quản lý và áp dụng mã giảm giá [Quân]")
public class VoucherController {

    private final VoucherService voucherService;

    @PostMapping("/vouchers/validate")
    public ApiResponse<VoucherQuote> validate(@Valid @RequestBody VoucherValidationRequest request) {
        return ApiResponse.ok(voucherService.validate(request.code(), request.subtotal()), "Voucher hợp lệ");
    }

    @GetMapping("/admin/vouchers")
    public ApiResponse<List<VoucherResponse>> list() {
        return ApiResponse.ok(voucherService.list(), "Danh sách voucher");
    }

    @GetMapping("/admin/vouchers/{id}")
    public ApiResponse<VoucherResponse> get(@PathVariable Long id) {
        return ApiResponse.ok(voucherService.get(id), "Thông tin voucher");
    }

    @PostMapping("/admin/vouchers")
    @ResponseStatus(HttpStatus.CREATED)
    public ApiResponse<VoucherResponse> create(@Valid @RequestBody VoucherRequest request) {
        return ApiResponse.created(voucherService.create(request), "Đã tạo voucher");
    }

    @PutMapping("/admin/vouchers/{id}")
    public ApiResponse<VoucherResponse> update(@PathVariable Long id, @Valid @RequestBody VoucherRequest request) {
        return ApiResponse.ok(voucherService.update(id, request), "Đã cập nhật voucher");
    }

    @PatchMapping("/admin/vouchers/{id}/status")
    public ApiResponse<VoucherResponse> setEnabled(@PathVariable Long id, @RequestParam boolean enabled) {
        return ApiResponse.ok(voucherService.setEnabled(id, enabled), "Đã cập nhật trạng thái voucher");
    }

    @DeleteMapping("/admin/vouchers/{id}")
    public ApiResponse<Void> disable(@PathVariable Long id) {
        voucherService.disable(id);
        return ApiResponse.ok(null, "Đã vô hiệu hóa voucher");
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> invalidId() {
        return ApiResponse.error(HttpStatus.BAD_REQUEST, "ID voucher phải là số nguyên");
    }
}
