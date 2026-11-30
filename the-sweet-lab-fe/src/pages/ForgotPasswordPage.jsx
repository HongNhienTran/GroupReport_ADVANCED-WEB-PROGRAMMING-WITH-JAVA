import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Mail } from 'lucide-react';
import { authApi } from '../api/authApi';

function ForgotPasswordPage() {
  const [email, setEmail] = useState('');
  const [error, setError] = useState('');
  const [successMsg, setSuccessMsg] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setSuccessMsg('');
    setSubmitting(true);
    try {
      await authApi.forgotPassword(email.trim());
      setSuccessMsg(
        'Đã tạo yêu cầu đặt lại mật khẩu. Vui lòng kiểm tra email để lấy liên kết hoặc mã token đặt lại mật khẩu.'
      );
    } catch (err) {
      setError(
        err.response?.data?.message || 'Không tìm thấy tài khoản với email này hoặc máy chủ đang bận.'
      );
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div className="auth-page">
      <div className="auth-card">
        <div className="auth-header">
          <Link to="/" className="brand-logo">
            The Sweet<span>Lab.</span>
          </Link>
          <h1>Quên Mật Khẩu</h1>
          <p>Nhập email tài khoản để nhận hướng dẫn đặt lại mật khẩu</p>
        </div>

        <form className="auth-form" onSubmit={handleSubmit}>
          {error && <div className="auth-error">{error}</div>}
          {successMsg && (
            <div
              style={{
                background: 'var(--mint-bg)',
                border: '1px solid #bbf7d0',
                color: 'var(--emerald-dark)',
                padding: '10px 12px',
                borderRadius: '10px',
                fontSize: '13px',
                lineHeight: 1.5,
              }}
            >
              {successMsg}
            </div>
          )}

          <div className="form-field">
            <label htmlFor="forgot-email">Email</label>
            <div className="input-box">
              <Mail size={17} color="#64748B" />
              <input
                id="forgot-email"
                type="email"
                value={email}
                onChange={(e) => setEmail(e.target.value)}
                placeholder="you@example.com"
                required
              />
            </div>
          </div>

          <button type="submit" className="auth-submit-btn" disabled={submitting}>
            {submitting ? 'Đang gửi yêu cầu...' : 'Gửi Yêu Cầu Đặt Lại'}
          </button>
        </form>

        <div className="auth-footer-links">
          Đã có mã token? <Link to="/reset-password">Đặt lại mật khẩu</Link>
          <div style={{ marginTop: '8px' }}>
            <Link to="/login">← Quay lại đăng nhập</Link>
          </div>
        </div>
      </div>
    </div>
  );
}

export default ForgotPasswordPage;
