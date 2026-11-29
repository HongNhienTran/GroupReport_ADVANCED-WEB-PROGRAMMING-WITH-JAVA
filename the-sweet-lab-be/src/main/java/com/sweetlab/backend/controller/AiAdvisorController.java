package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.AiAdvisorRequest;
import com.sweetlab.backend.dto.response.AiAdvisorResponse;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.service.AiAdvisorService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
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
    @Operation(summary = "Phân tích BMI, mục tiêu dinh dưỡng hoặc ảnh chụp cơ thể/bữa ăn (public)")
    public ResponseEntity<ApiResponse<AiAdvisorResponse>> analyze(@Valid @RequestBody AiAdvisorRequest request) {
        return ResponseEntity.ok(ApiResponse.ok(
                aiAdvisorService.analyze(request),
                "AI nutrition analysis completed"
        ));
    }
}
