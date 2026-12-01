package com.sweetlab.backend.controller;

import com.sweetlab.backend.dto.request.ContactRequest;
import com.sweetlab.backend.dto.response.ApiResponse;
import com.sweetlab.backend.service.EmailService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.tags.Tag;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/contacts")
@RequiredArgsConstructor
@Tag(name = "Contact", description = "Gửi tin nhắn liên hệ trực tiếp tới nhà sáng lập")
public class ContactController {

    private final EmailService emailService;

    @PostMapping
    @Operation(summary = "Gửi tin nhắn liên hệ nhà sáng lập qua Email SMTP (public)")
    public ResponseEntity<ApiResponse<Void>> sendContact(@Valid @RequestBody ContactRequest request) {
        emailService.sendFounderContactEmail(
                request.getName().trim(),
                request.getEmail().trim(),
                request.getSubject().trim(),
                request.getMessage().trim()
        );
        return ResponseEntity.ok(ApiResponse.ok(null, "Đã gửi tin nhắn tới nhà sáng lập thành công!"));
    }
}
