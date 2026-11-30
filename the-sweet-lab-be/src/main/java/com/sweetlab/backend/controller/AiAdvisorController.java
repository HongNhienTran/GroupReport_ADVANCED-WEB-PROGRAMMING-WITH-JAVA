package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.AiAdvisorRequest;
import com.sweetlab.backend.dto.response.AiAdvisorResponse;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.exception.UnauthorizedException;
import com.sweetlab.backend.security.CustomUserDetails;
import com.sweetlab.backend.service.AiAdvisorService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.util.StringUtils;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/ai/advisor")
@RequiredArgsConstructor
@Tag(name = "AI Nutrition Advisor", description = "Công cụ AI tính BMI/TDEE, tư vấn dinh dưỡng và phân tích ảnh nhanh cho khách hàng")
public class AiAdvisorController {

    private final AiAdvisorService aiAdvisorService;

    @PostMapping("/analyze")
    @Operation(summary = "Phân tích BMI (public) hoặc phân tích ảnh cơ thể/bữa ăn (yêu cầu đăng nhập)")
    public ResponseEntity<ApiResponse<AiAdvisorResponse>> analyze(
            @AuthenticationPrincipal CustomUserDetails userDetails,
            @Valid @RequestBody AiAdvisorRequest request
    ) {
        String mode = StringUtils.hasText(request.getMode())
                ? request.getMode().trim().toUpperCase()
                : "BMI_NUTRITION";

        boolean requiresAuth = "BODY_CHECK".equals(mode)
                || "MEAL_CHECK".equals(mode)
                || StringUtils.hasText(request.getImageBase64());

        if (requiresAuth && userDetails == null) {
            throw new UnauthorizedException("Vui lòng đăng nhập để sử dụng tính năng Khám nhanh qua ảnh và Soi calo.");
        }

        if ("BMI_NUTRITION".equals(mode)) {
            request.setImageBase64(null);
            request.setImageMimeType(null);
            request.setNotes(null);
        }

        return ResponseEntity.ok(ApiResponse.ok(
                aiAdvisorService.analyze(request),
                "AI nutrition analysis completed"
        ));
    }
}
