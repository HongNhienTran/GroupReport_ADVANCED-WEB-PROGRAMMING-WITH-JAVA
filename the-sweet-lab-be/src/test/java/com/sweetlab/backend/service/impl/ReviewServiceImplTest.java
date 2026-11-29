package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.ReviewRequest;
import com.sweetlab.backend.entity.Order;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.Review;
import com.sweetlab.backend.entity.ReviewId;
import com.sweetlab.backend.entity.User;
import com.sweetlab.backend.enums.ReviewStatus;
import com.sweetlab.backend.exception.AppException;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.repository.ReviewRepository;
import jakarta.persistence.EntityManager;
import jakarta.validation.Validation;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.NullSource;
import org.junit.jupiter.params.provider.ValueSource;
import org.mockito.ArgumentCaptor;
import org.springframework.http.HttpStatus;

import java.math.BigDecimal;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.Mockito.*;

class ReviewServiceImplTest {
    private final ReviewRepository reviews = mock(ReviewRepository.class);
    private final EntityManager entities = mock(EntityManager.class);
    private final ReviewServiceImpl service = new ReviewServiceImpl(reviews, entities);

    private final Long accountId = 10L;
    private final Long orderId = 20L;
    private final Long productId = 30L;
    private final ReviewRequest request = new ReviewRequest(orderId, BigDecimal.valueOf(5), "  Ngon  ");

    @Test
    void persistsRatingAndTrimmedCommentForTheBuyer() {
        var buyer = User.builder().id(40L).fullName("Quân").build();
        var order = Order.builder().id(orderId).user(buyer).build();
        var product = Product.builder().id(productId).build();
        when(reviews.lockDeliveredPurchase(accountId, orderId, productId)).thenReturn(Optional.of(order));
        when(entities.getReference(Product.class, productId)).thenReturn(product);

        var response = service.create(accountId, productId, request);

        var saved = ArgumentCaptor.forClass(Review.class);
        verify(entities).persist(saved.capture());
        assertThat(saved.getValue().getId()).isEqualTo(new ReviewId(orderId, productId));
        assertThat(saved.getValue().getUser()).isSameAs(buyer);
        assertThat(saved.getValue().getRating()).isEqualTo(5);
        assertThat(saved.getValue().getModerationStatus()).isEqualTo(ReviewStatus.VISIBLE);
        assertThat(saved.getValue().getComment()).isEqualTo("Ngon");
        assertThat(response.isVerifiedPurchase()).isTrue();
    }

    @Test
    void rejectsDuplicateReviewForTheSameOrderAndProduct() {
        var order = Order.builder().id(orderId).build();
        when(reviews.lockDeliveredPurchase(accountId, orderId, productId)).thenReturn(Optional.of(order));
        when(reviews.existsById(new ReviewId(orderId, productId))).thenReturn(true);

        assertThatThrownBy(() -> service.create(accountId, productId, request))
                .isInstanceOfSatisfying(AppException.class, ex -> assertThat(ex.getStatus()).isEqualTo(HttpStatus.CONFLICT));
        verifyNoInteractions(entities);
    }

    @Test
    void rejectsOrdersOutsideTheCustomersDeliveredPurchases() {
        when(reviews.lockDeliveredPurchase(accountId, orderId, productId)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.create(accountId, productId, request))
                .isInstanceOfSatisfying(AppException.class, ex -> assertThat(ex.getStatus()).isEqualTo(HttpStatus.FORBIDDEN));
        verifyNoInteractions(entities);
    }

    @Test
    void rejectsCommentLargerThanTheUtf8StorageLimit() {
        var tooLong = new ReviewRequest(orderId, BigDecimal.ONE, "ế".repeat(21_846));
        assertThatThrownBy(() -> service.create(accountId, productId, tooLong)).isInstanceOf(BadRequestException.class);
        verifyNoInteractions(reviews, entities);
    }

    @ParameterizedTest
    @NullSource
    @ValueSource(strings = {"0", "6", "2.5"})
    void rejectsMissingOutOfRangeAndFractionalRatings(BigDecimal rating) {
        try (var factory = Validation.buildDefaultValidatorFactory()) {
            var errors = factory.getValidator().validate(new ReviewRequest(orderId, rating, "Ngon"));
            assertThat(errors).extracting(error -> error.getPropertyPath().toString()).contains("rating");
        }
    }
}
