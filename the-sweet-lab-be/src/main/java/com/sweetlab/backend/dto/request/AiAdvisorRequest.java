package com.sweetlab.backend.dto.request;

import jakarta.validation.constraints.DecimalMax;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import lombok.Data;

@Data
public class AiAdvisorRequest {

    @DecimalMin(value = "50.0", message = "Chiều cao phải từ 50 cm trở lên")
    @DecimalMax(value = "250.0", message = "Chiều cao không hợp lệ")
    private Double heightCm;

    @DecimalMin(value = "20.0", message = "Cân nặng phải từ 20 kg trở lên")
    @DecimalMax(value = "300.0", message = "Cân nặng không hợp lệ")
    private Double weightKg;

    @Min(value = 10, message = "Tuổi phải từ 10 trở lên")
    @Max(value = 120, message = "Tuổi không hợp lệ")
    private Integer age;

    private String gender;        // MALE, FEMALE
    private String activityLevel; // SEDENTARY, LIGHT, MODERATE, ACTIVE, VERY_ACTIVE
    private String goal;          // LOSE_WEIGHT, MAINTAIN, GAIN_MUSCLE, LOW_SUGAR
    private String mode;          // BMI_NUTRITION, BODY_CHECK, MEAL_CHECK
    private String notes;
    private String imageBase64;
    private String imageMimeType;
}
