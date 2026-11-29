package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.dto.request.TrackingEventRequest;
import com.sweetlab.backend.dto.response.ProductSummaryResponse;
import com.sweetlab.backend.entity.Product;
import com.sweetlab.backend.entity.User;
import com.sweetlab.backend.entity.WishItem;
import com.sweetlab.backend.entity.WishItemId;
import com.sweetlab.backend.enums.BehaviorActionType;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.mapper.ProductMapper;
import com.sweetlab.backend.repository.ProductRepository;
import com.sweetlab.backend.repository.UserRepository;
import com.sweetlab.backend.repository.WishItemRepository;
import com.sweetlab.backend.service.TrackingService;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.extension.ExtendWith;
import org.mockito.ArgumentCaptor;
import org.mockito.InjectMocks;
import org.mockito.Mock;
import org.mockito.junit.jupiter.MockitoExtension;

import java.util.List;
import java.util.Optional;

import static org.assertj.core.api.Assertions.assertThat;
import static org.assertj.core.api.Assertions.assertThatThrownBy;
import static org.mockito.ArgumentMatchers.any;
import static org.mockito.ArgumentMatchers.eq;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.verifyNoInteractions;
import static org.mockito.Mockito.when;

@ExtendWith(MockitoExtension.class)
class WishlistServiceImplTest {

    private static final Long ACCOUNT_ID = 42L;
    private static final Long USER_ID = 7L;
    private static final Long PRODUCT_ID = 10L;

    @Mock private WishItemRepository wishItems;
    @Mock private UserRepository users;
    @Mock private ProductRepository products;
    @Mock private ProductMapper mapper;
    @Mock private TrackingService tracking;
    @InjectMocks private WishlistServiceImpl service;

    private final User owner = User.builder().id(USER_ID).build();
    private final Product product = Product.builder().id(PRODUCT_ID).build();
    private final WishItemId itemId = new WishItemId(USER_ID, PRODUCT_ID);

    @Test
    void listsOnlyItemsForTheAuthenticatedAccountProfile() {
        ProductSummaryResponse summary = ProductSummaryResponse.builder().id(PRODUCT_ID).build();
        when(users.findByAccountId(ACCOUNT_ID)).thenReturn(Optional.of(owner));
        when(wishItems.findByUserIdOrderByAddedAtDescIdProductIdDesc(USER_ID))
                .thenReturn(List.of(WishItem.builder().product(product).build()));
        when(mapper.toSummary(product)).thenReturn(summary);

        assertThat(service.getWishlist(ACCOUNT_ID)).containsExactly(summary);
        verifyNoInteractions(tracking);
    }

    @Test
    void savesAndTracksNewItemForTheAuthenticatedOwner() {
        stubExistingProductAndOwner();

        service.addToWishlist(ACCOUNT_ID, PRODUCT_ID);

        ArgumentCaptor<WishItem> item = ArgumentCaptor.forClass(WishItem.class);
        verify(wishItems).save(item.capture());
        assertThat(item.getValue().getId()).isEqualTo(itemId);
        assertThat(item.getValue().getUser()).isSameAs(owner);
        assertThat(item.getValue().getProduct()).isSameAs(product);

        ArgumentCaptor<TrackingEventRequest> event = ArgumentCaptor.forClass(TrackingEventRequest.class);
        verify(tracking).trackEvent(eq(ACCOUNT_ID), event.capture());
        assertThat(event.getValue().getActionType()).isEqualTo(BehaviorActionType.WISHLIST);
        assertThat(event.getValue().getProductId()).isEqualTo(PRODUCT_ID);
    }

    @Test
    void repeatedAddReturnsProductWithoutSavingOrTrackingAgain() {
        stubExistingProductAndOwner();
        ProductSummaryResponse summary = ProductSummaryResponse.builder().id(PRODUCT_ID).build();
        when(wishItems.existsById(itemId)).thenReturn(true);
        when(mapper.toSummary(product)).thenReturn(summary);

        assertThat(service.addToWishlist(ACCOUNT_ID, PRODUCT_ID)).isSameAs(summary);

        verify(wishItems, never()).save(any());
        verifyNoInteractions(tracking);
    }

    @Test
    void missingProductIsRejectedWithoutSavingOrTracking() {
        when(wishItems.lockOwnerByAccountId(ACCOUNT_ID)).thenReturn(Optional.of(owner));
        when(products.findById(PRODUCT_ID)).thenReturn(Optional.empty());

        assertThatThrownBy(() -> service.addToWishlist(ACCOUNT_ID, PRODUCT_ID))
                .isInstanceOf(ResourceNotFoundException.class);

        verify(wishItems, never()).save(any());
        verifyNoInteractions(tracking);
    }

    @Test
    void removalUsesOnlyTheOwnersKeyAndAcceptsAnAbsentItem() {
        when(wishItems.lockOwnerByAccountId(ACCOUNT_ID)).thenReturn(Optional.of(owner));

        service.removeFromWishlist(ACCOUNT_ID, PRODUCT_ID);

        verify(wishItems).deleteById(itemId);
        verifyNoInteractions(products, tracking);
    }

    private void stubExistingProductAndOwner() {
        when(wishItems.lockOwnerByAccountId(ACCOUNT_ID)).thenReturn(Optional.of(owner));
        when(products.findById(PRODUCT_ID)).thenReturn(Optional.of(product));
    }

    @Test
    void emptyWishlistReturnsAnEmptyList() {
        when(users.findByAccountId(ACCOUNT_ID)).thenReturn(Optional.of(owner));
        assertThat(service.getWishlist(ACCOUNT_ID)).isEmpty();
        verifyNoInteractions(mapper, tracking);
    }

    @Test
    void missingOwnerCannotMutateAnyWishlist() {
        assertThatThrownBy(() -> service.addToWishlist(ACCOUNT_ID, PRODUCT_ID))
                .isInstanceOf(ResourceNotFoundException.class);
        assertThatThrownBy(() -> service.removeFromWishlist(ACCOUNT_ID, PRODUCT_ID))
                .isInstanceOf(ResourceNotFoundException.class);
        verify(wishItems, never()).deleteById(any());
        verify(wishItems, never()).save(any());
        verifyNoInteractions(products, tracking);
    }

    @Test
    void failedInsertDoesNotEmitTracking() {
        stubExistingProductAndOwner();
        when(wishItems.save(any(WishItem.class))).thenThrow(new IllegalStateException("write failed"));
        assertThatThrownBy(() -> service.addToWishlist(ACCOUNT_ID, PRODUCT_ID))
                .isInstanceOf(IllegalStateException.class);
        verifyNoInteractions(tracking);
    }
}
