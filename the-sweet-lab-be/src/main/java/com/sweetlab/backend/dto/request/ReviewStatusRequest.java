package com.sweetlab.backend.dto.request;

import com.fasterxml.jackson.annotation.JsonAnySetter;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Pattern;

public record ReviewStatusRequest(@NotNull @Pattern(regexp = "VISIBLE|HIDDEN") String status) {
    @JsonAnySetter
    public void rejectOtherField(String name, Object value) {
        throw new IllegalArgumentException("Chỉ được cập nhật trạng thái đánh giá");
    }
}
