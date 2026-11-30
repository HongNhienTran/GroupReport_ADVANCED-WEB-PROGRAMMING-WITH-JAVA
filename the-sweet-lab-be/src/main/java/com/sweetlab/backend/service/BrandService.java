package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.request.BrandRequest;
import com.sweetlab.backend.dto.response.BrandDetailAnalyticsResponse;
import com.sweetlab.backend.dto.response.BrandPerformanceResponse;
import com.sweetlab.backend.dto.response.BrandResponse;

import java.time.LocalDateTime;
import java.util.List;

public interface BrandService {

    List<BrandResponse> getAll();

    BrandResponse getById(Long id);

    BrandResponse getBySlug(String slug);

    BrandResponse create(BrandRequest request);

    BrandResponse update(Long id, BrandRequest request);

    void delete(Long id);

    List<BrandPerformanceResponse> getAllBrandPerformance(LocalDateTime fromDate, LocalDateTime toDate);

    BrandDetailAnalyticsResponse getBrandDetailAnalytics(Long id, LocalDateTime fromDate, LocalDateTime toDate);
}
