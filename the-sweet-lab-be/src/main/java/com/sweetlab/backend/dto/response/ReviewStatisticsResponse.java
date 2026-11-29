package com.sweetlab.backend.dto.response;

public record ReviewStatisticsResponse(long total, double averageRating, long visible, long hidden) {}
