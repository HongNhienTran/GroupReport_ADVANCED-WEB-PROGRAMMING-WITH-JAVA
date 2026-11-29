import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import { Star } from 'lucide-react';
import { useAuth } from '../../context/AuthContext';
import { catalogApi } from '../../api/catalogApi';
import { reviewError } from '../../api/reviewApi';
import { useOrderReviewStatus, notifyReviewCreated } from '../../hooks/useOrderReviewStatus';
import ReviewFields from '../review/ReviewFields';

function ReviewForm({ accountId, productId, onCreated, onConflict }) {
  const { rows, error, reload } = useOrderReviewStatus(accountId, productId);
  const [orderId, setOrderId] = useState(null);
  const [busy, setBusy] = useState(false);
  const [notice, setNotice] = useState('');
  const available = rows?.filter((order) => order.status === 'DELIVERED' && !order.reviewed) ?? [];
  const selected = available.find((order) => order.orderId === orderId) ?? available[0];
  return <div>
    {notice && <p role="status">{notice}</p>}
    {error && <p role="alert">{error} <button type="button" onClick={reload}>Thử lại</button></p>}
    {!rows && !error && <p role="status">Đang kiểm tra đơn hàng…</p>}
    {rows && !selected && <p>{!rows.length ? 'Bạn chưa mua sản phẩm này.'
      : rows.some((order) => order.reviewed && order.status === 'DELIVERED')
        ? 'Bạn đã đánh giá sản phẩm cho tất cả đơn đủ điều kiện.'
        : 'Bạn có thể đánh giá khi đơn chứa sản phẩm này đã được giao thành công.'}</p>}
    {selected && <div>
      <label>Đơn hàng đã giao{' '}
        <select disabled={busy} value={selected.orderId} onChange={(event) => setOrderId(Number(event.target.value))}>
          {available.map((order) => <option key={order.orderId} value={order.orderId}>{order.orderCode}</option>)}
        </select>
      </label>
      <ReviewFields key={selected.orderId} orderId={selected.orderId} productId={productId} onBusyChange={setBusy}
        onCreated={(row) => {
          notifyReviewCreated(accountId, productId, row.orderId);
          setNotice('Đã gửi đánh giá.');
          onCreated(row);
        }} onConflict={(message) => { setNotice(message); reload(); onConflict(); }} />
    </div>}
  </div>;
}

function ProductReviewsSection({ productId, averageRating = 0, reviewCount = 0, onSummaryChange }) {
  const { isAuthenticated, user } = useAuth();
  const [reviews, setReviews] = useState(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let current = true;
    async function load() {
      setError(''); setLoading(true);
      try {
        const { data } = await catalogApi.getProductReviews(productId);
        if (current) setReviews(data);
      } catch (err) { if (current) setError(reviewError(err)); }
      finally { if (current) setLoading(false); }
    }
    load();
    return () => { current = false; };
  }, [productId, attempt]);

  useEffect(() => {
    if (reviews === null) return;
    const count = reviews.length;
    const totalStars = reviews.reduce((sum, row) => sum + row.rating, 0);
    onSummaryChange(productId, count ? Math.round(totalStars * 10 / count) / 10 : 0, count);
  }, [productId, reviews, onSummaryChange]);
  function refresh() { setAttempt((n) => n + 1); }
  function reviewCreated(row) {
    setReviews((rows) => [row, ...rows.filter((r) => r.orderId !== row.orderId)]);
    refresh();
  }
  return (
    <section className="nutrition-card">
      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', flexWrap: 'wrap', gap: '12px', marginBottom: '18px' }}>
        <h2 style={{ margin: 0, fontSize: '18px', fontWeight: 800 }}>
          Đánh Giá Từ Khách Hàng ({reviewCount})
        </h2>
        <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', background: 'var(--mint-bg)', color: 'var(--emerald-dark)', padding: '6px 14px', borderRadius: '999px', fontWeight: 700, fontSize: '14px' }}>
          <Star size={16} fill="#FACC15" color="#FACC15" />
          <span>{reviewCount > 0 ? averageRating.toFixed(1) : '0.0'} / 5.0</span>
        </div>
      </div>

      {!isAuthenticated ? <p><Link to="/login">Đăng nhập</Link> để đánh giá sản phẩm đã mua.</p>
        : user?.role !== 'CUSTOMER' ? <p>Chỉ tài khoản khách hàng được viết đánh giá.</p>
        : reviews !== null && <ReviewForm key={`${productId}-${user.accountId}`} accountId={user.accountId} productId={productId}
            onCreated={reviewCreated}
            onConflict={refresh} />}
      {error && <p role="alert">{error} <button type="button" onClick={refresh}>Thử lại</button></p>}
      {reviews === null ? loading && <p role="status">Đang tải đánh giá…</p>
        : reviews.length === 0 ? (
        <div style={{ color: 'var(--slate)', fontSize: '13.5px', padding: '12px 0' }}>
          Sản phẩm này chưa có đánh giá nào.
        </div>
      ) : (
        <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
          {reviews.map((rev) => {
            const initial = rev.userFullName ? rev.userFullName.trim().charAt(0).toUpperCase() : 'K';
            const dateStr = rev.createdAt
              ? new Date(rev.createdAt).toLocaleString('vi-VN')
              : '';
            return (
              <div
                key={`${rev.orderId}-${rev.productId}`}
                style={{
                  border: '1px solid #eef2f6',
                  borderRadius: '12px',
                  padding: '14px 16px',
                  background: '#f8fafc',
                }}
              >
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '8px', gap: '10px' }}>
                  <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                    <span className="user-avatar-circle" style={{ width: '32px', height: '32px', fontSize: '13px' }}>
                      {initial}
                    </span>
                    <div>
                      <div style={{ fontWeight: 700, fontSize: '13.5px', color: 'var(--navy)' }}>
                        {rev.userFullName}
                        {rev.verifiedPurchase && <span className="review-verified">Đã mua hàng</span>}
                      </div>
                      <div style={{ fontSize: '11.5px', color: 'var(--slate)' }}>{dateStr}</div>
                    </div>
                  </div>

                  <div aria-label={`${rev.rating} trên 5 sao`} style={{ display: 'inline-flex', gap: '2px' }}>
                    {[1, 2, 3, 4, 5].map((s) => (
                      <Star
                        key={s}
                        size={14}
                        fill={s <= rev.rating ? '#FACC15' : 'none'}
                        color={s <= rev.rating ? '#FACC15' : '#CBD5E1'}
                      />
                    ))}
                  </div>
                </div>
                <p style={{ margin: 0, fontSize: '13.5px', color: '#334155', lineHeight: 1.55 }}>
                  {rev.comment}
                </p>
              </div>
            );
          })}
        </div>
      )}
    </section>
  );
}

export default ProductReviewsSection;
