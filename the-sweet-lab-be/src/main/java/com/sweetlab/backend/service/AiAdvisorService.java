package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.AiAdvisorRequest;
import com.sweetlab.backend.dto.response.AiAdvisorResponse;

public interface AiAdvisorService {
    AiAdvisorResponse analyze(AiAdvisorRequest request);
}
