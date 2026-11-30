package com.sweetlab.backend.service.impl;

import com.sweetlab.backend.config.PayOsProperties;
import com.sweetlab.backend.dto.request.PayOsWebhookRequest;
import com.sweetlab.backend.dto.response.PayOsPaymentLinkResponse;
import com.sweetlab.backend.dto.response.PaymentResponse;
import com.sweetlab.backend.entity.Order;
import com.sweetlab.backend.entity.OrderItem;
import com.sweetlab.backend.entity.Payment;
import com.sweetlab.backend.entity.User;
import com.sweetlab.backend.enums.OrderStatus;
import com.sweetlab.backend.enums.PaymentMethod;
import com.sweetlab.backend.enums.PaymentStatus;
import com.sweetlab.backend.exception.BadRequestException;
import com.sweetlab.backend.exception.ForbiddenException;
import com.sweetlab.backend.exception.ResourceNotFoundException;
import com.sweetlab.backend.exception.UnauthorizedException;
import com.sweetlab.backend.mapper.OrderMapper;
import com.sweetlab.backend.repository.OrderRepository;
import com.sweetlab.backend.repository.PaymentRepository;
import com.sweetlab.backend.repository.UserRepository;
import com.sweetlab.backend.service.PaymentService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.math.RoundingMode;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ConcurrentHashMap;

/**
 * [PHÂN CÔNG: QUANG - Nhánh feat/quang-order-payment-shipment]
 * Nhiệm vụ: Triển khai nghiệp vụ thanh toán COD / BANKING / PayOS và đồng bộ trạng thái giao dịch.
 */
@Slf4j
@Service
@RequiredArgsConstructor
public class PaymentServiceImpl implements PaymentService {

    private static final DateTimeFormatter TXN_TIME_FMT = DateTimeFormatter.ofPattern("yyyyMMddHHmmss");
    private static final ConcurrentHashMap<Long, Object> PAYOS_VERIFY_LOCKS = new ConcurrentHashMap<>();

    private final PaymentRepository paymentRepository;
    private final OrderRepository orderRepository;
    private final UserRepository userRepository;
    private final OrderMapper orderMapper;
    private final PayOsProperties payOsProperties;
    private final PayOsClient payOsClient;

    @Override
    @Transactional
    public Payment createPayment(Order order, PaymentMethod method, BigDecimal amount) {
        if (order == null || order.getId() == null) {
            throw new BadRequestException("Đơn hàng chưa được khởi tạo hợp lệ để tạo thanh toán");
        }
        if (method == null) {
            throw new BadRequestException("Phương thức thanh toán không được để trống");
        }

        String txCode = generateTransactionCode();
        Payment payment = Payment.builder()
                .order(order)
                .transactionCode(txCode)
                .method(method)
                .status(PaymentStatus.PENDING)
                .amount(amount != null ? amount : BigDecimal.ZERO)
                .build();

        Payment saved = paymentRepository.save(payment);
        order.setPayment(saved);
        return saved;
    }

    @Override
    @Transactional
    public PaymentResponse confirmPayment(Long orderId, String transactionCode) {
        return handlePaymentCallback(orderId, PaymentStatus.SUCCESS, transactionCode);
    }

    @Override
    @Transactional
    public PaymentResponse handlePaymentCallback(Long orderId, PaymentStatus newStatus, String transactionCode) {
        if (newStatus == null) {
            throw new BadRequestException("Trạng thái thanh toán không hợp lệ");
        }

        Payment payment = paymentRepository.findByOrderId(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy thông tin thanh toán của đơn hàng #" + orderId));

        Order order = payment.getOrder();
        PaymentStatus currentStatus = payment.getStatus();

        if (currentStatus == PaymentStatus.REFUNDED && newStatus != PaymentStatus.REFUNDED) {
            throw new BadRequestException("Giao dịch đã hoàn tiền không thể chuyển sang trạng thái khác");
        }

        if (order != null && order.getStatus() == OrderStatus.DELIVERED && currentStatus == PaymentStatus.SUCCESS) {
            throw new BadRequestException("Đơn hàng đã giao và thanh toán thành công, không thể chỉnh sửa giao dịch");
        }

        if (newStatus == PaymentStatus.SUCCESS && order != null && order.getStatus() == OrderStatus.CANCELLED) {
            throw new BadRequestException("Không thể xác nhận thanh toán cho đơn hàng đã hủy");
        }

        if (newStatus == PaymentStatus.REFUNDED && currentStatus != PaymentStatus.SUCCESS && currentStatus != PaymentStatus.REFUNDED) {
            throw new BadRequestException("Chỉ có thể hoàn tiền cho giao dịch đã thanh toán thành công");
        }

        if (transactionCode != null && !transactionCode.isBlank()) {
            payment.setTransactionCode(transactionCode.trim());
        }

        payment.setStatus(newStatus);
        if (newStatus == PaymentStatus.SUCCESS && payment.getPaidAt() == null) {
            payment.setPaidAt(LocalDateTime.now());
        }

        Payment saved = paymentRepository.save(payment);
        return orderMapper.toPaymentResponse(saved);
    }

    @Override
    @Transactional
    public void syncPaymentOnOrderDelivered(Order order) {
        Payment payment = resolvePayment(order);
        if (payment == null) {
            return;
        }
        if (payment.getStatus() == PaymentStatus.PENDING) {
            payment.setStatus(PaymentStatus.SUCCESS);
            if (payment.getPaidAt() == null) {
                payment.setPaidAt(LocalDateTime.now());
            }
            paymentRepository.save(payment);
        }
    }

    @Override
    @Transactional
    public void syncPaymentOnOrderCancelledOrReturned(Order order, boolean isCancelled) {
        Payment payment = resolvePayment(order);
        if (payment == null) {
            return;
        }
        if (payment.getStatus() == PaymentStatus.SUCCESS) {
            payment.setStatus(PaymentStatus.REFUNDED);
            paymentRepository.save(payment);
        } else if (isCancelled && payment.getStatus() == PaymentStatus.PENDING) {
            payment.setStatus(PaymentStatus.FAILED);
            paymentRepository.save(payment);
        }
    }

    @Override
    @Transactional
    public PayOsPaymentLinkResponse createPayOsPaymentLink(Long accountId, Long orderId) {
        User user = resolveAuthenticatedUser(accountId);
        Order order = orderRepository.findById(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy đơn hàng #" + orderId));

        if (!order.getUser().getId().equals(user.getId())) {
            throw new ForbiddenException("Bạn không có quyền tạo link thanh toán cho đơn hàng này");
        }

        if (order.getStatus() == OrderStatus.CANCELLED || order.getStatus() == OrderStatus.RETURNED) {
            throw new BadRequestException("Không thể thanh toán cho đơn hàng đã hủy hoặc đã hoàn trả");
        }

        Payment payment = paymentRepository.findByOrderId(orderId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy thông tin thanh toán của đơn hàng #" + orderId));

        if (payment.getMethod() != PaymentMethod.BANKING) {
            throw new BadRequestException("Đơn hàng này không sử dụng phương thức chuyển khoản ngân hàng (BANKING)");
        }

        if (payment.getStatus() == PaymentStatus.SUCCESS) {
            throw new BadRequestException("Đơn hàng này đã được thanh toán thành công");
        }

        long amountVnd = payment.getAmount().setScale(0, RoundingMode.HALF_UP).longValue();
        if (amountVnd <= 0) {
            throw new BadRequestException("Số tiền thanh toán phải lớn hơn 0 VNĐ");
        }

        long payosOrderCode = generatePayOsOrderCode(order.getId());
        String description = "DH " + order.getOrderCode();

        List<Map<String, Object>> payosItems = order.getItems() == null
                ? List.of()
                : order.getItems().stream()
                        .map(this::toPayOsItem)
                        .toList();

        PayOsClient.PayOsLinkData linkData = payOsClient.createPaymentLink(
                payosOrderCode,
                amountVnd,
                description,
                order.getShippingRecipientName(),
                order.getShippingPhone(),
                order.getShippingAddress(),
                payosItems
        );

        payment.setTransactionCode(String.valueOf(linkData.orderCode()));
        payment.setStatus(PaymentStatus.PENDING);
        paymentRepository.save(payment);

        return PayOsPaymentLinkResponse.builder()
                .orderId(order.getId())
                .orderCode(order.getOrderCode())
                .payosOrderCode(linkData.orderCode())
                .amount(payment.getAmount())
                .checkoutUrl(linkData.checkoutUrl())
                .qrCode(linkData.qrCode())
                .status(linkData.status())
                .build();
    }

    @Override
    @Transactional
    public PaymentResponse verifyPayOsPayment(Long accountId, Long payosOrderCode) {
        User user = resolveAuthenticatedUser(accountId);
        if (payosOrderCode == null || payosOrderCode <= 0) {
            throw new BadRequestException("Mã giao dịch PayOS không hợp lệ");
        }

        Object lock = PAYOS_VERIFY_LOCKS.computeIfAbsent(payosOrderCode, k -> new Object());
        synchronized (lock) {
            Payment payment = paymentRepository.findByTransactionCode(String.valueOf(payosOrderCode))
                    .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy giao dịch PayOS #" + payosOrderCode));

            Order order = payment.getOrder();
            if (order == null || !order.getUser().getId().equals(user.getId())) {
                throw new ForbiddenException("Bạn không có quyền xác thực giao dịch này");
            }

            if (payment.getStatus() == PaymentStatus.SUCCESS || order.getStatus() == OrderStatus.CANCELLED) {
                return orderMapper.toPaymentResponse(payment);
            }

            PayOsClient.PayOsPaymentInfo info = payOsClient.getPaymentInfo(payosOrderCode);
            if ("PAID".equalsIgnoreCase(info.status())) {
                payment.setStatus(PaymentStatus.SUCCESS);
                if (payment.getPaidAt() == null) {
                    payment.setPaidAt(LocalDateTime.now());
                }
                paymentRepository.saveAndFlush(payment);
                log.info("Verified PayOS payment PAID via return URL for orderCode={} (payosOrderCode={})",
                        order.getOrderCode(), payosOrderCode);
            }

            return orderMapper.toPaymentResponse(payment);
        }
    }

    @Override
    @Transactional
    public void handlePayOsWebhook(PayOsWebhookRequest webhook) {
        if (!payOsProperties.isConfigured()) {
            log.warn("Received PayOS webhook while PayOS is not configured; ignoring");
            return;
        }
        if (webhook == null || webhook.getData() == null) {
            throw new BadRequestException("Dữ liệu webhook PayOS không hợp lệ");
        }

        Object rawOrderCode = webhook.getData().get("orderCode");
        if (rawOrderCode != null && "123".equals(String.valueOf(rawOrderCode))) {
            // PayOS dashboard sends a sample ping (orderCode=123) when registering webhook URL
            log.info("Received PayOS webhook verification ping (orderCode=123)");
            return;
        }

        if (!payOsClient.verifyWebhookSignature(webhook.getData(), webhook.getSignature())) {
            throw new BadRequestException("Chữ ký webhook PayOS không hợp lệ");
        }

        boolean isSuccess = "00".equals(webhook.getCode())
                && (webhook.getSuccess() == null || Boolean.TRUE.equals(webhook.getSuccess()));
        if (!isSuccess || rawOrderCode == null) {
            log.info("Ignored non-success PayOS webhook: code={}, orderCode={}", webhook.getCode(), rawOrderCode);
            return;
        }

        String txCode = String.valueOf(rawOrderCode);
        paymentRepository.findByTransactionCode(txCode).ifPresentOrElse(payment -> {
            Order order = payment.getOrder();
            if (payment.getStatus() == PaymentStatus.SUCCESS) {
                log.info("PayOS webhook already processed for transactionCode={}", txCode);
                return;
            }
            if (order != null && order.getStatus() == OrderStatus.CANCELLED) {
                log.warn("Received PayOS payment webhook for CANCELLED orderCode={}", order.getOrderCode());
                return;
            }
            payment.setStatus(PaymentStatus.SUCCESS);
            if (payment.getPaidAt() == null) {
                payment.setPaidAt(LocalDateTime.now());
            }
            paymentRepository.save(payment);
            log.info("Marked payment SUCCESS via PayOS webhook for transactionCode={}", txCode);
        }, () -> log.warn("No local payment found for PayOS webhook orderCode={}", txCode));
    }

    private User resolveAuthenticatedUser(Long accountId) {
        if (accountId == null) {
            throw new UnauthorizedException("Vui lòng đăng nhập để thực hiện thanh toán");
        }
        return userRepository.findByAccountId(accountId)
                .orElseThrow(() -> new ResourceNotFoundException("Không tìm thấy hồ sơ người dùng"));
    }

    private Map<String, Object> toPayOsItem(OrderItem item) {
        Map<String, Object> map = new LinkedHashMap<>();
        String name = item.getProductName() + " - " + item.getVariantName();
        map.put("name", name.length() <= 100 ? name : name.substring(0, 100));
        map.put("quantity", item.getQuantity());
        map.put("price", item.getUnitPrice().setScale(0, RoundingMode.HALF_UP).longValue());
        return map;
    }

    private long generatePayOsOrderCode(Long orderId) {
        long epochSeconds = System.currentTimeMillis() / 1000L;
        long suffix = (orderId != null ? Math.abs(orderId) % 10000L : 0L);
        return epochSeconds * 10000L + suffix;
    }

    private Payment resolvePayment(Order order) {
        if (order == null) {
            return null;
        }
        if (order.getPayment() != null) {
            return order.getPayment();
        }
        return order.getId() != null ? paymentRepository.findByOrderId(order.getId()).orElse(null) : null;
    }

    private String generateTransactionCode() {
        String randomSuffix = UUID.randomUUID().toString().replace("-", "").substring(0, 6).toUpperCase();
        return "TXN-" + LocalDateTime.now().format(TXN_TIME_FMT) + "-" + randomSuffix;
    }
}
