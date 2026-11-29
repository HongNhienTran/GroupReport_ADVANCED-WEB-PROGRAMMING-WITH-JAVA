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
import com.sweetlab.backend.service.WishlistService;
import com.sweetlab.backend.service.TrackingService;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: Triển khai nghiệp vụ Wishlist từ WishItemRepository.
 */
@Service
@RequiredArgsConstructor
public class WishlistServiceImpl implements WishlistService {

    private final WishItemRepository wishItemRepository;
    private final UserRepository userRepository;
    private final ProductRepository productRepository;
    private final ProductMapper productMapper;
    private final TrackingService trackingService;

    @Override
    @Transactional(readOnly = true)
    public List<ProductSummaryResponse> getWishlist(Long accountId) {
        User user = userRepository.findByAccountId(accountId)
                .orElseThrow(() -> new ResourceNotFoundException("User profile not found"));
        return wishItemRepository.findByUserIdOrderByAddedAtDescIdProductIdDesc(user.getId()).stream()
                .map(WishItem::getProduct)
                .map(productMapper::toSummary)
                .toList();
    }

    @Override
    @Transactional
    public ProductSummaryResponse addToWishlist(Long accountId, Long productId) {
        User user = lockOwner(accountId);
        Product product = productRepository.findById(productId)
                .orElseThrow(() -> new ResourceNotFoundException("Product not found"));
        WishItemId id = new WishItemId(user.getId(), productId);
        if (!wishItemRepository.existsById(id)) {
            wishItemRepository.save(WishItem.builder().id(id).user(user).product(product).build());

            TrackingEventRequest event = new TrackingEventRequest();
            event.setProductId(productId);
            event.setActionType(BehaviorActionType.WISHLIST);
            trackingService.trackEvent(accountId, event);
        }
        return productMapper.toSummary(product);
    }

    @Override
    @Transactional
    public void removeFromWishlist(Long accountId, Long productId) {
        User user = lockOwner(accountId);
        wishItemRepository.deleteById(new WishItemId(user.getId(), productId));
    }

    private User lockOwner(Long accountId) {
        // Serialize writes for this owner, including when there is no wishlist row to lock yet.
        return wishItemRepository.lockOwnerByAccountId(accountId)
                .orElseThrow(() -> new ResourceNotFoundException("User profile not found"));
    }
}
