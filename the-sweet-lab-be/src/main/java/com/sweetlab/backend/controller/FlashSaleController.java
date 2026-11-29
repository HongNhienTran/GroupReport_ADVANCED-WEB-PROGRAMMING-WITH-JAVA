package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.FlashSaleRequest;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.dto.response.FlashSaleResponse;
import com.sweetlab.backend.service.FlashSaleService;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.method.annotation.MethodArgumentTypeMismatchException;
import java.util.List;

@RestController
@RequestMapping("/api/v1")
@RequiredArgsConstructor
@Tag(name = "Flash Sale")
public class FlashSaleController {
    private final FlashSaleService service;

    @GetMapping("/flash-sales/active")
    public ApiResponse<List<FlashSaleResponse>> active() {
        return ApiResponse.ok(service.active(), "Flash Sale đang diễn ra");
    }

    @GetMapping("/flash-sales/{id}/items")
    public ApiResponse<List<FlashSaleResponse.Item>> items(@PathVariable Long id) {
        return ApiResponse.ok(service.activeItems(id), "Biến thể đang ưu đãi");
    }

    @GetMapping("/admin/flash-sales")
    public ApiResponse<List<FlashSaleResponse>> list() {
        return ApiResponse.ok(service.list(), "Danh sách Flash Sale");
    }

    @GetMapping("/admin/flash-sales/{id}")
    public ApiResponse<FlashSaleResponse> get(@PathVariable Long id) {
        return ApiResponse.ok(service.get(id), "Chi tiết Flash Sale");
    }

    @PostMapping("/admin/flash-sales")
    @ResponseStatus(HttpStatus.CREATED)
    public ApiResponse<FlashSaleResponse> create(@Valid @RequestBody FlashSaleRequest request) {
        return ApiResponse.created(service.create(request), "Đã tạo Flash Sale");
    }

    @PutMapping("/admin/flash-sales/{id}")
    public ApiResponse<FlashSaleResponse> update(@PathVariable Long id, @Valid @RequestBody FlashSaleRequest request) {
        return ApiResponse.ok(service.update(id, request), "Đã cập nhật Flash Sale");
    }

    @DeleteMapping("/admin/flash-sales/{id}")
    public ApiResponse<Void> cancel(@PathVariable Long id) {
        service.cancel(id);
        return ApiResponse.ok(null, "Đã vô hiệu hóa Flash Sale");
    }

    @PostMapping("/admin/flash-sales/{id}/reactivate")
    public ApiResponse<FlashSaleResponse> reactivate(@PathVariable Long id) {
        return ApiResponse.ok(service.reactivate(id), "Đã kích hoạt lại Flash Sale");
    }

    @ExceptionHandler(MethodArgumentTypeMismatchException.class)
    @ResponseStatus(HttpStatus.BAD_REQUEST)
    public ApiResponse<Void> invalidId() {
        return ApiResponse.error(HttpStatus.BAD_REQUEST, "ID phải là số nguyên");
    }
}
