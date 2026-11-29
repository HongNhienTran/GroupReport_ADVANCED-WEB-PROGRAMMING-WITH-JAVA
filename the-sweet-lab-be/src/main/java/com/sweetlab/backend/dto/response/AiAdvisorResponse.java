package com.sweetlab.backend.dto.response;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiAdvisorResponse {
    private Double bmi;
    private String bmiCategory;
    private Double bmr;
    private Double tdee;
    private Integer targetCalories;
    private Integer proteinGrams;
    private Integer carbsGrams;
    private Integer fatGrams;
    private String summary;
    private List<String> recommendations;
    private String photoAnalysis;
    private List<String> suggestedKeywords;
    private List<ProductSummaryResponse> suggestedProducts;
    private String disclaimer;
    private String aiProvider;
}
