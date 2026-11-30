package com.sweetlab.backend.service;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.mail.SimpleMailMessage;
import org.springframework.mail.javamail.JavaMailSender;
import org.springframework.stereotype.Service;
import org.springframework.util.StringUtils;

@Slf4j
@Service
public class EmailService {

    @Autowired(required = false)
    private JavaMailSender mailSender;

    @Value("${spring.mail.username:}")
    private String fromEmail;

    @Value("${app.frontend-url:http://localhost:5173}")
    private String frontendUrl;

    public void sendPasswordResetEmail(String toEmail, String token) {
        if (mailSender == null || !StringUtils.hasText(fromEmail)) {
            log.warn("SMTP chưa cấu hình (MAIL_USERNAME/MAIL_PASSWORD trống). Bỏ qua gửi email đặt lại mật khẩu tới {}", toEmail);
            return;
        }

        String resetLink = frontendUrl + "/reset-password?token=" + token;
        SimpleMailMessage message = new SimpleMailMessage();
        message.setFrom(fromEmail);
        message.setTo(toEmail);
        message.setSubject("[The Sweet Lab] Đặt lại mật khẩu tài khoản");
        message.setText("""
                Xin chào,

                Bạn vừa yêu cầu đặt lại mật khẩu cho tài khoản The Sweet Lab.
                Nhấn vào liên kết sau để đặt lại mật khẩu (hiệu lực 15 phút):
                %s

                Hoặc nhập mã token sau vào trang Đặt lại mật khẩu:
                %s

                Nếu bạn không thực hiện yêu cầu này, vui lòng bỏ qua email.
                """.formatted(resetLink, token));

        mailSender.send(message);
        log.info("Đã gửi email đặt lại mật khẩu tới {}", toEmail);
    }
}
