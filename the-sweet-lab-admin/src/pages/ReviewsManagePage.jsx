import { useEffect, useRef, useState } from 'react';
import { Eye, EyeOff, Image as ImageIcon, MessageSquare, RotateCcw, Search, Star, X } from 'lucide-react';
import AdminLayout from '../layouts/AdminLayout';
import { reviewApi } from '../api/reviewApi';
import '../styles/reviews.css';

const statusLabels = { VISIBLE: 'Đang hiển thị', HIDDEN: 'Đã ẩn' };
const timeFormat = new Intl.DateTimeFormat('vi-VN', { dateStyle: 'short', timeStyle: 'short' });
const cards = [
  ['total', 'Tổng số đánh giá', MessageSquare], ['averageRating', 'Điểm trung bình', Star],
  ['visible', statusLabels.VISIBLE, Eye], ['hidden', statusLabels.HIDDEN, EyeOff],
];

function errorText(error) {
  const body = error.response?.data;
  return Object.values(body?.errors ?? {}).join('. ') || body?.message || 'Không kết nối được với máy chủ.';
}

function Product({ row }) {
  return <span className="review-admin-product">
    {row.thumbnailUrl ? <img className="thumb-sm" src={row.thumbnailUrl} alt="" />
      : <span className="thumb-sm review-admin-placeholder"><ImageIcon size={18} /></span>}
    <strong>{row.productName}</strong>
  </span>;
}

function Status({ value }) {
  return <span className={`status-pill review-status-${value}`}>{statusLabels[value]}</span>;
}

function ReviewDialog({ row, mode, onClose, onSaved }) {
  const dialog = useRef(null);
  const [detail, setDetail] = useState(null);
  const [error, setError] = useState('');
  const [saving, setSaving] = useState(false);
  const [attempt, setAttempt] = useState(0);
  const action = row.status === 'VISIBLE' ? 'Ẩn' : 'Khôi phục';
  useEffect(() => {
    const element = dialog.current;
    element.showModal();
    return () => element.close();
  }, []);
  useEffect(() => {
    if (mode !== 'detail') return;
    let active = true;
    setError('');
    reviewApi.detail(row).then(({ data }) => { if (active) setDetail(data); })
      .catch((err) => { if (active) setError(errorText(err)); });
    return () => { active = false; };
  }, [row, mode, attempt]);

  async function confirm() {
    setSaving(true);
    setError('');
    try {
      const { message } = await reviewApi.setStatus(row, row.status === 'VISIBLE' ? 'HIDDEN' : 'VISIBLE');
      onSaved(message);
    } catch (err) {
      setError(errorText(err));
      setSaving(false);
    }
  }

  return <dialog ref={dialog} className="modal-card review-admin-dialog" aria-labelledby="review-dialog-title"
    onCancel={(event) => { event.preventDefault(); if (!saving) onClose(); }}>
    <div className="modal-header"><h3 id="review-dialog-title">{mode === 'detail' ? 'Chi tiết đánh giá' : action + ' đánh giá?'}</h3>
      <button className="icon-action-btn" aria-label="Đóng" disabled={saving} onClick={onClose}><X size={18} /></button>
    </div>
    {error && <div className="error-banner" role="alert">{error} {mode === 'detail' &&
      <button className="btn-secondary" onClick={() => setAttempt(attempt + 1)}>Thử lại</button>}</div>}
    {mode === 'detail' ? (detail ? <>
      <Product row={detail} />
      <dl className="review-admin-details">
        <dt>Khách hàng</dt><dd>{detail.customerName}</dd>
        <dt>Mã đơn hàng</dt><dd>{detail.orderCode}</dd>
        <dt>Thời gian</dt><dd>{timeFormat.format(new Date(detail.createdAt))}</dd>
        <dt>Số sao</dt><dd>{detail.rating} / 5</dd>
        <dt>Trạng thái</dt><dd><Status value={detail.status} /></dd>
        <dt>Nhận xét</dt><dd className="review-admin-text">{detail.comment || 'Chưa có nhận xét.'}</dd>
      </dl>
    </> : !error && <p role="status">Đang tải đánh giá…</p>) : <>
      <Product row={row} />
      <p>Đánh giá {row.rating} sao của {row.customerName} trong đơn {row.orderCode} sẽ
        {row.status === 'VISIBLE' ? ' được ẩn khỏi trang sản phẩm.' : ' hiển thị lại trên trang sản phẩm.'}</p>
      <div className="modal-footer">
        <button className="btn-secondary" disabled={saving} onClick={onClose}>Hủy</button>
        <button className="btn-primary" disabled={saving} onClick={confirm}>{saving ? 'Đang lưu…' : action + ' đánh giá'}</button>
      </div>
    </>}
  </dialog>;
}

export default function ReviewsManagePage() {
  const [search, setSearch] = useState('');
  const [query, setQuery] = useState({ keyword: '', productId: '', rating: '', status: '', sort: 'newest', page: 0 });
  const [page, setPage] = useState(null);
  const [analytics, setAnalytics] = useState(null);
  const [analyticsError, setAnalyticsError] = useState('');
  const [stats, setStats] = useState(null);
  const [listError, setListError] = useState('');
  const [statsError, setStatsError] = useState('');
  const [notice, setNotice] = useState('');
  const [dialog, setDialog] = useState(null);
  const [revision, setRevision] = useState(0);
  const reload = () => setRevision((value) => value + 1);
  const filter = (field, value) => setQuery((old) => ({ ...old, [field]: value, page: 0 }));

  useEffect(() => {
    let active = true;
    setStatsError('');
    setStats(null);
    setAnalytics(null); setAnalyticsError('');
    reviewApi.analytics().then(({ data }) => { if (active) setAnalytics(data); }).catch(err => { if (active) setAnalyticsError(errorText(err)); });
    reviewApi.statistics().then(({ data }) => { if (active) setStats(data); })
      .catch((err) => { if (active) setStatsError(errorText(err)); });
    return () => { active = false; };
  }, [revision]);
  useEffect(() => {
    let active = true;
    setPage(null);
    setListError('');
    reviewApi.list({ ...query, productId: query.productId || undefined, rating: query.rating || undefined, status: query.status || undefined })
      .then(({ data }) => {
        if (!active) return;
        const lastPage = Math.max(0, data.totalPages - 1);
        if (query.page > lastPage) setQuery((old) => ({ ...old, page: lastPage }));
        else setPage(data);
      }).catch((err) => { if (active) setListError(errorText(err)); });
    return () => { active = false; };
  }, [query, revision]);

  return <AdminLayout title="Quản lý đánh giá">
    <div className="stats-grid">{cards.map(([key, label, Icon]) =>
      <div className="stat-card" key={key}><div><div className="stat-label">{label}</div>
        <div className="stat-value">{!stats ? '—' : key === 'averageRating'
          ? stats[key].toLocaleString('vi-VN', { maximumFractionDigits: 1 }) : stats[key].toLocaleString('vi-VN')}</div>
      </div><span className="stat-icon"><Icon size={20} /></span></div>)}</div>
    {statsError && <div className="error-banner" role="alert">Không tải được thống kê. {statsError}</div>}
    {analyticsError && <p role="alert">{analyticsError}</p>}
    {analytics && <section className="panel-card"><h2>Phân tích đánh giá sản phẩm</h2>
      {[5,4,3,2,1].map(n => <div key={n}>{n} sao: <progress max={stats?.total || 1} value={analytics.counts[n-1]} /> {analytics.counts[n-1]}</div>)}
      <p>Tích cực: {analytics.counts[3]+analytics.counts[4]} · Trung lập: {analytics.counts[2]} · Tiêu cực: {analytics.counts[0]+analytics.counts[1]}</p>
      {(() => { const ranked = analytics.products.filter(p => p.count >= 3).sort((a,b) => b.average-a.average || b.count-a.count); return <p>Cao nhất: {ranked[0]?.name || 'Chưa đủ dữ liệu'} · Thấp nhất: {ranked.at(-1)?.name || 'Chưa đủ dữ liệu'} (ít nhất 3 đánh giá)</p>; })()}
      <details><summary>Thống kê từng sản phẩm</summary><table className="data-table"><thead><tr><th>Sản phẩm</th><th>Điểm trung bình</th><th>Số đánh giá</th></tr></thead><tbody>{analytics.products.map(p => <tr key={p.productId}><td>{p.name}</td><td>{p.average.toFixed(2)}</td><td>{p.count}</td></tr>)}</tbody></table></details>
    </section>}
    <section className="panel-card">
      <div className="panel-header"><h2>Đánh giá sản phẩm</h2>
        <button className="btn-secondary" onClick={reload}>Tải lại</button></div>
      <div className="toolbar-group review-admin-toolbar">
        <form onSubmit={(e) => { e.preventDefault(); filter('keyword', search.trim()); }}>
          <input className="search-input" type="search" maxLength={255} aria-label="Từ khóa tìm đánh giá"
            placeholder="Sản phẩm, khách, mã đơn, nhận xét" value={search} onChange={(e) => setSearch(e.target.value)} />
          <button className="btn-secondary" type="submit"><Search size={15} /> Tìm</button>
        </form>
        <select className="select-input" aria-label="Lọc theo sản phẩm" value={query.productId} onChange={e => filter('productId', e.target.value)}><option value="">Tất cả sản phẩm</option>{analytics?.products.map(p => <option key={p.productId} value={p.productId}>{p.name}</option>)}</select>
        <select className="select-input" aria-label="Lọc theo số sao" value={query.rating} onChange={(e) => filter('rating', e.target.value)}>
          <option value="">Tất cả số sao</option>{[1,2,3,4,5].map(n => <option key={n} value={n}>{n} sao</option>)}</select>
        <select className="select-input" aria-label="Lọc theo trạng thái" value={query.status} onChange={(e) => filter('status', e.target.value)}>
          <option value="">Tất cả trạng thái</option>{Object.entries(statusLabels).map(([v, label]) => <option key={v} value={v}>{label}</option>)}</select>
        <select className="select-input" aria-label="Sắp xếp" value={query.sort} onChange={(e) => filter('sort', e.target.value)}>
          <option value="newest">Mới nhất</option><option value="oldest">Cũ nhất</option>
          <option value="rating_desc">Sao cao nhất</option><option value="rating_asc">Sao thấp nhất</option></select>
      </div>
      {notice && <p className="review-admin-notice" role="status">{notice}</p>}
      {listError ? <div className="error-banner" role="alert">{listError}</div> : !page ?
        <p className="review-admin-message" role="status">Đang tải đánh giá…</p> : !page.content.length ?
        <p className="review-admin-message">Không có đánh giá phù hợp.</p> :
        <div className="review-admin-scroll"><table className="data-table">
          <thead><tr>{['Sản phẩm', 'Khách hàng / Mã đơn', 'Số sao', 'Nhận xét', 'Thời gian', 'Trạng thái', 'Thao tác']
            .map(label => <th key={label}>{label}</th>)}</tr></thead>
          <tbody>{page.content.map(row => <tr key={row.orderId + '-' + row.productId}>
            <td><Product row={row} /></td><td>{row.customerName}<br /><small>{row.orderCode}</small></td>
            <td><span className="review-admin-rating">{row.rating} <Star size={14} fill="currentColor" aria-label="sao" /></span></td>
            <td><span className="review-admin-excerpt">{row.comment || '—'}</span></td>
            <td>{timeFormat.format(new Date(row.createdAt))}</td><td><Status value={row.status} /></td>
            <td><div className="review-admin-actions">
              <button className="icon-action-btn" title="Xem chi tiết" aria-label={'Xem chi tiết đơn ' + row.orderCode}
                onClick={() => setDialog({ row, mode: 'detail' })}><Search size={16} /></button>
              <button className="icon-action-btn" title={row.status === 'VISIBLE' ? 'Ẩn đánh giá' : 'Khôi phục đánh giá'}
                aria-label={(row.status === 'VISIBLE' ? 'Ẩn đánh giá đơn ' : 'Khôi phục đánh giá đơn ') + row.orderCode}
                onClick={() => setDialog({ row, mode: 'confirm' })}>
                {row.status === 'VISIBLE' ? <EyeOff size={16} /> : <RotateCcw size={16} />}</button>
            </div></td></tr>)}</tbody></table></div>}
      {page && page.totalPages > 1 && <nav className="review-admin-pages" aria-label="Phân trang đánh giá">
        <button className="btn-secondary" disabled={page.page === 0} onClick={() => setQuery({ ...query, page: page.page - 1 })}>Trước</button>
        <span>Trang {page.page + 1} / {page.totalPages}</span>
        <button className="btn-secondary" disabled={page.last} onClick={() => setQuery({ ...query, page: page.page + 1 })}>Sau</button>
      </nav>}
    </section>
    {dialog && <ReviewDialog {...dialog} onClose={() => setDialog(null)}
      onSaved={(message) => { setDialog(null); setNotice(message); reload(); }} />}
  </AdminLayout>;
}
