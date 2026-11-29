import { useState } from 'react';
import { CheckCircle2, Clock, Mail, Send, User } from 'lucide-react';
import MainLayout from '../layouts/MainLayout';
import '../styles/about.css';

const FOUNDER_EMAIL = 'thesweetlab.contact@gmail.com';

function AboutPage() {
  const [form, setForm] = useState({
    name: '',
    email: '',
    subject: '',
    message: '',
  });
  const [sent, setSent] = useState(false);

  const handleChange = (field, value) => {
    setSent(false);
    setForm((prev) => ({ ...prev, [field]: value }));
  };

  const handleSubmit = (e) => {
    e.preventDefault();
    const subject = encodeURIComponent(
      form.subject.trim() || `[The Sweet Lab] Tin nhắn từ ${form.name.trim() || 'Khách hàng'}`
    );
    const body = encodeURIComponent(
      `Họ tên: ${form.name.trim()}\nEmail phản hồi: ${form.email.trim()}\n\nNội dung:\n${form.message.trim()}`
    );
    window.location.href = `mailto:${FOUNDER_EMAIL}?subject=${subject}&body=${body}`;
    setSent(true);
  };

  return (
    <MainLayout>
      <section className="about-page">
        <div className="container">
          <div className="about-grid">
            <aside className="about-card">
              <h1>Nhà sáng lập The Sweet Lab</h1>
              <p className="about-subtitle">
                Mọi góp ý, câu hỏi hoặc liên hệ hợp tác xin gửi trực tiếp đến nhà sáng lập qua
                thông tin bên dưới.
              </p>

              <div className="founder-info-list">
                <div className="founder-info-item">
                  <div className="founder-info-icon">
                    <User size={18} />
                  </div>
                  <div>
                    <span>Nhà sáng lập</span>
                    <strong>The Sweet Lab Founder</strong>
                  </div>
                </div>

                <div className="founder-info-item">
                  <div className="founder-info-icon">
                    <Mail size={18} />
                  </div>
                  <div>
                    <span>Email liên hệ</span>
                    <a href={`mailto:${FOUNDER_EMAIL}`}>{FOUNDER_EMAIL}</a>
                  </div>
                </div>

                <div className="founder-info-item">
                  <div className="founder-info-icon">
                    <Clock size={18} />
                  </div>
                  <div>
                    <span>Giờ hoạt động</span>
                    <strong>08:00 - 21:30 hàng ngày</strong>
                  </div>
                </div>
              </div>
            </aside>

            <div className="about-card">
              <h2>Gửi tin nhắn đến nhà sáng lập</h2>
              <p className="about-subtitle">
                Điền thông tin bên dưới để gửi tin nhắn trực tiếp tới {FOUNDER_EMAIL}.
              </p>

              <form className="about-form" onSubmit={handleSubmit}>
                <div className="about-form-row">
                  <div className="about-field">
                    <label htmlFor="about-name">Họ và tên</label>
                    <input
                      id="about-name"
                      type="text"
                      required
                      placeholder="Nguyễn Văn A"
                      value={form.name}
                      onChange={(e) => handleChange('name', e.target.value)}
                    />
                  </div>

                  <div className="about-field">
                    <label htmlFor="about-email">Email của bạn</label>
                    <input
                      id="about-email"
                      type="email"
                      required
                      placeholder="ban@example.com"
                      value={form.email}
                      onChange={(e) => handleChange('email', e.target.value)}
                    />
                  </div>
                </div>

                <div className="about-field">
                  <label htmlFor="about-subject">Tiêu đề</label>
                  <input
                    id="about-subject"
                    type="text"
                    required
                    placeholder="Góp ý sản phẩm / Liên hệ hợp tác..."
                    value={form.subject}
                    onChange={(e) => handleChange('subject', e.target.value)}
                  />
                </div>

                <div className="about-field">
                  <label htmlFor="about-message">Nội dung tin nhắn</label>
                  <textarea
                    id="about-message"
                    rows={5}
                    required
                    placeholder="Nhập tin nhắn bạn muốn gửi đến nhà sáng lập..."
                    value={form.message}
                    onChange={(e) => handleChange('message', e.target.value)}
                  />
                </div>

                {sent && (
                  <div className="about-success-box">
                    <CheckCircle2 size={18} />
                    <span>
                      Đã mở ứng dụng email để gửi tin nhắn đến {FOUNDER_EMAIL}.
                    </span>
                  </div>
                )}

                <button type="submit" className="about-submit-btn">
                  <Send size={16} />
                  Gửi tin nhắn
                </button>
              </form>
            </div>
          </div>
        </div>
      </section>
    </MainLayout>
  );
}

export default AboutPage;
