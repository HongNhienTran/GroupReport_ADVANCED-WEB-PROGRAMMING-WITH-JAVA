package com.sweetlab.backend.service;

import com.sweetlab.backend.dto.response.OrderResponse;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.support.TransactionSynchronization;
import org.springframework.transaction.support.TransactionSynchronizationManager;
import org.springframework.web.servlet.mvc.method.annotation.SseEmitter;

import java.io.IOException;
import java.util.List;
import java.util.Map;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

@Slf4j
@Service
public class RealtimeEventService {

    private static final long SSE_TIMEOUT_MS = 30 * 60 * 1000L;

    private final List<SseEmitter> adminEmitters = new CopyOnWriteArrayList<>();
    private final Map<Long, List<SseEmitter>> customerEmitters = new ConcurrentHashMap<>();

    public SseEmitter subscribeAdmin() {
        SseEmitter emitter = new SseEmitter(SSE_TIMEOUT_MS);
        adminEmitters.add(emitter);
        emitter.onCompletion(() -> adminEmitters.remove(emitter));
        emitter.onTimeout(() -> adminEmitters.remove(emitter));
        emitter.onError((ex) -> adminEmitters.remove(emitter));
        sendInitialPing(emitter);
        return emitter;
    }

    public SseEmitter subscribeCustomer(Long accountId) {
        SseEmitter emitter = new SseEmitter(SSE_TIMEOUT_MS);
        List<SseEmitter> list = customerEmitters.computeIfAbsent(accountId, k -> new CopyOnWriteArrayList<>());
        list.add(emitter);

        Runnable cleanup = () -> {
            list.remove(emitter);
            if (list.isEmpty()) {
                customerEmitters.remove(accountId, list);
            }
        };
        emitter.onCompletion(cleanup);
        emitter.onTimeout(cleanup);
        emitter.onError((ex) -> cleanup.run());
        sendInitialPing(emitter);
        return emitter;
    }

    public void publishOrderEventAfterCommit(String eventName, OrderResponse order, Long customerAccountId) {
        if (order == null) {
            return;
        }
        if (TransactionSynchronizationManager.isSynchronizationActive()) {
            TransactionSynchronizationManager.registerSynchronization(new TransactionSynchronization() {
                @Override
                public void afterCommit() {
                    dispatchOrderEvent(eventName, order, customerAccountId);
                }
            });
        } else {
            dispatchOrderEvent(eventName, order, customerAccountId);
        }
    }

    private void dispatchOrderEvent(String eventName, OrderResponse order, Long customerAccountId) {
        for (SseEmitter emitter : adminEmitters) {
            sendEvent(emitter, eventName, order, () -> adminEmitters.remove(emitter));
        }
        if (customerAccountId != null) {
            List<SseEmitter> list = customerEmitters.get(customerAccountId);
            if (list != null) {
                for (SseEmitter emitter : list) {
                    sendEvent(emitter, eventName, order, () -> list.remove(emitter));
                }
            }
        }
    }

    private void sendInitialPing(SseEmitter emitter) {
        try {
            emitter.send(SseEmitter.event().name("connected").data("ok"));
        } catch (IOException ex) {
            log.debug("Initial SSE ping failed: {}", ex.getMessage());
        }
    }

    private void sendEvent(SseEmitter emitter, String eventName, Object payload, Runnable onDead) {
        try {
            emitter.send(SseEmitter.event().name(eventName).data(payload));
        } catch (IOException | IllegalStateException ex) {
            onDead.run();
        }
    }
}
