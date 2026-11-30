import { useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { Eye, EyeOff, KeyRound, Lock } from 'lucide-react';
import { authApi } from '../api/authApi';

function ResetPasswordPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();

  const [token, setToken] = useState(() => searchParams.get('token') || '');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [showPassword, setShowPassword] = useState(false);
  const [error, setError] = useState('');
  const [successMsg, setSuccessMsg] = useState('');
  const [submitting, setSubmitting] = useState(false);

  const handleSubmit = async (e) => {
    e.preventDefault();
    setError('');
    setSuccessMsg('');

    if (newPassword.length < 6) {
      setError('Mật khẩu mới phải có ít nhất 6 ký tự.');
      return;
    }
    if (newPassword !== confirmPassword) {
      setError('Mật khẩu xác nhận không khớp.');
      return;
    }

    setSubmitting(true);
    try {
      await authApi.resetPassword({ token: token.trim(), newPassword });
      setSuccessMsg('Đặt lại mật khẩu thành công! Đang chuyển về trang đăng nhập...');
      setTimeout(() => navigate('/login'), 1500);
    } catch (err) {
      setError(
        err.response?.data?.message || 'Mã token không hợp lệ hoặc đã hết hạn.'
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
          <h1>Đặt Lại Mật Khẩu</h1>
          <p>Nhập mã token từ email và mật khẩu mới của bạn</p>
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
              }}
            >
              {successMsg}
            </div>
          )}

          <div className="form-field">
            <label htmlFor="reset-token">Mã token xác nhận</label>
            <div className="input-box">
              <KeyRound size={17} color="#64748B" />
              <input
                id="reset-token"
                type="text"
                value={token}
                onChange={(e) => setToken(e.target.value)}
                placeholder="Dán mã token nhận từ email"
                required
              />
            </div>
          </div>

          <div className="form-field">
            <label htmlFor="new-password">Mật khẩu mới</label>
            <div className="input-box">
              <Lock size={17} color="#64748B" />
              <input
                id="new-password"
                type={showPassword ? 'text' : 'password'}
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                placeholder="Ít nhất 6 ký tự"
                required
              />
              <button
                type="button"
                className="toggle-pwd-btn"
                onClick={() => setShowPassword((prev) => !prev)}
                aria-label="Ẩn/hiện mật khẩu"
              >
                {showPassword ? <EyeOff size={17} /> : <Eye size={17} />}
              </button>
            </div>
          </div>

          <div className="form-field">
            <label htmlFor="confirm-password">Xác nhận mật khẩu mới</label>
            <div className="input-box">
              <Lock size={17} color="#64748B" />
              <input
                id="confirm-password"
                type={showPassword ? 'text' : 'password'}
                value={confirmPassword}
                onChange={(e) => setConfirmPassword(e.target.value)}
                placeholder="Nhập lại mật khẩu mới"
                required
              />
            </div>
          </div>

          <button type="submit" className="auth-submit-btn" disabled={submitting}>
            {submitting ? 'Đang cập nhật...' : 'Xác Nhận Đặt Lại'}
          </button>
        </form>

        <div className="auth-footer-links">
          <Link to="/login">← Quay lại đăng nhập</Link>
        </div>
      </div>
    </div>
  );
}

export default ResetPasswordPage;
