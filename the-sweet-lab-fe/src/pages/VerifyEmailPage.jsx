import { useEffect, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import { CheckCircle2, KeyRound, Mail } from 'lucide-react';
import { authApi } from '../api/authApi';

function VerifyEmailPage() {
  const [searchParams] = useSearchParams();
  const navigate = useNavigate();

  const initialToken = searchParams.get('token') || '';
  const initialEmail = searchParams.get('email') || '';

  const [token, setToken] = useState(initialToken);
  const [email, setEmail] = useState(initialEmail);
  const [statusMsg, setStatusMsg] = useState('');
  const [errorMsg, setErrorMsg] = useState('');
  const [verified, setVerified] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [resending, setResending] = useState(false);

  useEffect(() => {
    if (!initialToken) return;
    let active = true;
    setSubmitting(true);
    authApi
      .verifyEmail(initialToken)
      .then(() => {
        if (!active) return;
        setVerified(true);
        setStatusMsg('Xác nhận email thành công! Tài khoản của bạn đã được kích hoạt.');
      })
      .catch((err) => {
        if (!active) return;
        setErrorMsg(
          err.response?.data?.message || 'Mã xác nhận email không hợp lệ hoặc đã hết hạn.'
        );
      })
      .finally(() => {
        if (active) setSubmitting(false);
      });
    return () => {
      active = false;
    };
  }, [initialToken]);

  const handleVerify = async (e) => {
    e.preventDefault();
    setErrorMsg('');
    setStatusMsg('');
    setSubmitting(true);
    try {
      await authApi.verifyEmail(token.trim());
      setVerified(true);
      setStatusMsg('Xác nhận email thành công! Đang chuyển về trang đăng nhập...');
      setTimeout(() => navigate('/login'), 1500);
    } catch (err) {
      setErrorMsg(
        err.response?.data?.message || 'Mã xác nhận email không hợp lệ hoặc đã hết hạn.'
      );
    } finally {
      setSubmitting(false);
    }
  };

  const handleResend = async () => {
    if (!email.trim()) {
      setErrorMsg('Vui lòng nhập email để gửi lại mã xác nhận.');
      return;
    }
    setErrorMsg('');
    setStatusMsg('');
    setResending(true);
    try {
      await authApi.resendVerification(email.trim());
      setStatusMsg(`Đã gửi lại email xác nhận tới ${email.trim()}.`);
    } catch (err) {
      setErrorMsg(
        err.response?.data?.message || 'Không thể gửi lại email xác nhận lúc này.'
      );
    } finally {
      setResending(false);
    }
  };

  return (
    <div className="auth-page">
      <div className="auth-card">
        <div className="auth-header">
          <Link to="/" className="brand-logo">
            The Sweet<span>Lab.</span>
          </Link>
          <h1>Xác Nhận Email</h1>
          <p>
            {initialEmail
              ? `Chúng tôi đã gửi liên kết/mã kích hoạt tới ${initialEmail}`
              : 'Nhập mã xác nhận từ email để kích hoạt tài khoản của bạn'}
          </p>
        </div>

        {errorMsg && <div className="auth-error" style={{ marginBottom: '14px' }}>{errorMsg}</div>}
        {statusMsg && (
          <div
            style={{
              background: 'var(--mint-bg)',
              border: '1px solid #bbf7d0',
              color: 'var(--emerald-dark)',
              padding: '12px 14px',
              borderRadius: '10px',
              fontSize: '13.5px',
              marginBottom: '14px',
              display: 'flex',
              alignItems: 'center',
              gap: '8px',
            }}
          >
            <CheckCircle2 size={17} />
            <span>{statusMsg}</span>
          </div>
        )}

        {verified ? (
          <Link
            to="/login"
            className="auth-submit-btn"
            style={{ display: 'block', textAlign: 'center', textDecoration: 'none' }}
          >
            Đăng Nhập Ngay
          </Link>
        ) : (
          <>
            <form className="auth-form" onSubmit={handleVerify}>
              <div className="form-field">
                <label htmlFor="verify-token">Mã xác nhận</label>
                <div className="input-box">
                  <KeyRound size={17} color="#64748B" />
                  <input
                    id="verify-token"
                    type="text"
                    value={token}
                    onChange={(e) => setToken(e.target.value)}
                    placeholder="Dán mã xác nhận từ email"
                    required
                  />
                </div>
              </div>

              <button type="submit" className="auth-submit-btn" disabled={submitting}>
                {submitting ? 'Đang xác nhận...' : 'Kích Hoạt Tài Khoản'}
              </button>
            </form>

            <div style={{ marginTop: '18px', paddingTop: '16px', borderTop: '1px solid var(--border)' }}>
              <div className="form-field" style={{ marginBottom: '10px' }}>
                <label htmlFor="resend-email">Chưa nhận được email? Gửi lại:</label>
                <div className="input-box">
                  <Mail size={17} color="#64748B" />
                  <input
                    id="resend-email"
                    type="email"
                    value={email}
                    onChange={(e) => setEmail(e.target.value)}
                    placeholder="you@example.com"
                  />
                </div>
              </div>
              <button
                type="button"
                onClick={handleResend}
                disabled={resending}
                style={{
                  width: '100%',
                  padding: '10px 14px',
                  borderRadius: '12px',
                  border: '1px solid var(--border)',
                  background: '#ffffff',
                  color: 'var(--navy)',
                  fontWeight: 600,
                  fontSize: '13.5px',
                }}
              >
                {resending ? 'Đang gửi lại...' : 'Gửi lại email xác nhận'}
              </button>
            </div>
          </>
        )}

        <div className="auth-footer-links">
          <Link to="/login">← Quay lại đăng nhập</Link>
        </div>
      </div>
    </div>
  );
}

export default VerifyEmailPage;
