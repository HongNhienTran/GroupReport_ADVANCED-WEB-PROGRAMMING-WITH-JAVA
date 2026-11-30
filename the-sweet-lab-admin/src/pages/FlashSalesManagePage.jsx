import { useNavigate, useParams, useLocation } from 'react-router-dom';
import { Fragment, useEffect, useState } from 'react';
import { Ban, Pencil, Play, Plus } from 'lucide-react';
import AdminLayout from '../layouts/AdminLayout';
import { adminApi } from '../api/adminApi';
import { flashSaleApi } from '../api/flashSaleApi';

const blank = { title: '', startTime: '', endTime: '', items: [] };
const labels = { ACTIVE: 'Đang diễn ra', UPCOMING: 'Sắp bắt đầu', ENDED: 'Đã kết thúc', CANCELLED: 'Đã vô hiệu hóa' };
const money = (value) => Number(value).toLocaleString('vi-VN') + ' ₫';
function errorText(err) {
  const body = err.response?.data;
  return body?.errors ? Object.values(body.errors).join('. ') : body?.message || 'Không kết nối được máy chủ.';
}

function ProductVariants({ productId, items, onAdd }) {
  const [product, setProduct] = useState(null);
  const [error, setError] = useState('');
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let current = true;
    adminApi.getProductById(productId).then(({ data }) => {
      if (current) setProduct(data);
    }).catch(err => { if (current) setError(errorText(err)); });
    return () => { current = false; };
  }, [productId, attempt]);
  const variants = product?.variants?.filter(v => (v.active ?? v.isActive) && v.stockQuantity > 0) || [];
  if (error) return <p role="alert">{error} <button type="button" className="btn-secondary" onClick={() => { setError(''); setAttempt(n => n + 1); }}>Thử lại</button></p>;
  if (!product) return <p>Đang tải biến thể…</p>;
  if (!variants.length) return <p>Không còn biến thể đang bán có tồn kho.</p>;
  return <div style={{ padding: 12, background: '#f1f8f5', borderRadius: 8 }}>
    <strong>Biến thể: {product.name}</strong>
    <table className="data-table"><thead><tr><th>Biến thể</th><th>SKU</th><th>Giá bán</th><th>Tồn kho</th><th>Chọn</th></tr></thead><tbody>
      {variants.map(v => {
        const selected = items.some(i => String(i.variantId) === String(v.id));
        return <tr key={v.id}><td>{v.name}</td><td>{v.sku}</td><td>{money(v.price)}</td><td>{v.stockQuantity}</td><td>
          <button type="button" className="btn-secondary" disabled={selected} onClick={() => onAdd({ variantId: v.id, productName: product.name, variantName: v.name, sku: v.sku, regularPrice: v.price, stockQuantity: v.stockQuantity, flashSalePrice: '', quantityLimit: 1, soldQuantity: 0 })}>{selected ? 'Đã chọn' : <><Plus size={14} /> Chọn</>}</button>
        </td></tr>;
      })}
    </tbody></table>
  </div>;
}

function VariantPicker({ items, onAdd }) {
  const [keyword, setKeyword] = useState('');
  const [page, setPage] = useState(0);
  const [catalog, setCatalog] = useState(null);
  const [expanded, setExpanded] = useState({});
  const [error, setError] = useState('');
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let current = true;
    const timer = setTimeout(() => {
      adminApi.getProducts({ keyword: keyword.trim(), page, size: 5 }).then(({ data }) => {
        if (current) setCatalog(data);
      }).catch(err => { if (current) setError(errorText(err)); });
    }, 200);
    return () => { current = false; clearTimeout(timer); };
  }, [keyword, page, attempt]);
  function resetCatalog() { setCatalog(null); setError(''); }
  return <fieldset><legend>Chọn sản phẩm giảm giá</legend>
    <p>Chọn sản phẩm rồi chọn quy cách hoặc biến thể muốn giảm giá.</p>
    <label className="form-group">Tìm theo tên sản phẩm<input type="search" placeholder="Nhập tên sản phẩm cần tìm..." value={keyword} onChange={e => { resetCatalog(); setKeyword(e.target.value); setPage(0); }} /></label>
    <div style={{ overflowX: 'auto' }}><table className="data-table"><thead><tr><th>Ảnh</th><th>Sản phẩm</th><th>Chọn</th></tr></thead><tbody>
      {catalog?.content.map(p => <Fragment key={p.id}>
        <tr><td>{p.thumbnailUrl && <img src={p.thumbnailUrl} alt="" width="56" height="56" style={{ objectFit: 'cover' }} />}</td><td>{p.name}</td><td><button type="button" className="btn-secondary" aria-expanded={!!expanded[p.id]} onClick={() => setExpanded(prev => ({ ...prev, [p.id]: !prev[p.id] }))}>{expanded[p.id] ? 'Thu gọn' : 'Xem biến thể'}</button></td></tr>
        {expanded[p.id] && <tr><td colSpan={3}><ProductVariants productId={p.id} items={items} onAdd={onAdd} /></td></tr>}
      </Fragment>)}
    </tbody></table>{!catalog && !error && <p>Đang tải…</p>}{catalog?.content.length === 0 && <p>Không tìm thấy sản phẩm phù hợp.</p>}</div>
    {catalog && catalog.totalPages > 0 && <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
      <button type="button" className="btn-secondary" disabled={!page} onClick={() => { resetCatalog(); setPage(page - 1); }}>Trang trước</button>
      <span>Trang {page + 1}/{catalog.totalPages}</span>
      <button type="button" className="btn-secondary" disabled={page + 1 >= catalog.totalPages} onClick={() => { resetCatalog(); setPage(page + 1); }}>Trang sau</button>
    </div>}
    {error && <p role="alert">{error} <button type="button" className="btn-secondary" onClick={() => { setError(''); setAttempt(n => n + 1); }}>Thử lại</button></p>}
  </fieldset>;
}

export default function FlashSalesManagePage() {
  const navigate = useNavigate();
  const { id } = useParams();
  const location = useLocation();
  const creating = location.pathname.endsWith('/new');
  const viewing = Boolean(id) && !location.pathname.endsWith('/edit');
  const formPage = creating || Boolean(id);
  const [rows, setRows] = useState([]);
  const [now, setNow] = useState(Date.now());
  const [renew, setRenew] = useState(null);
  const [newEnd, setNewEnd] = useState('');
  useEffect(() => { const timer = setInterval(() => setNow(Date.now()), 1000); return () => clearInterval(timer); }, []);
  const expired = row => Date.parse(row.endTime) <= now;
  const expiredCount = rows.filter(expired).length;
  function openRenew(row) { setRenew(row); setNewEnd(''); setError(''); setNotice(''); }

  const [loading, setLoading] = useState(true);
  const [busy, setBusy] = useState(false);
  const [form, setForm] = useState(null);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let current = true;
    flashSaleApi.list().then(({ data }) => { if (current) setRows(data); })
      .catch((err) => { if (current) setError(errorText(err)); })
      .finally(() => { if (current) setLoading(false); });
    return () => { current = false; };
  }, [attempt]);
  useEffect(() => {
    if (!formPage) { setForm(null); return; }
    if (creating) { setForm(blank); return; }
    if (!loading) {
      const row = rows.find((v) => String(v.id) === id);
      setForm(row ? { ...row } : null);
    }
  }, [formPage, creating, id, rows, loading]);
  function reload() { setError(''); setLoading(true); setAttempt((n) => n + 1); }
  function edit(value) { setError(''); setNotice(''); navigate(!value ? '/flash-sales' : value.id ? `/flash-sales/${value.id}/edit` : '/flash-sales/new'); }
  function field(key, value) { setForm((f) => ({ ...f, [key]: value })); }
  function itemField(id, key, value) {
    field('items', form.items.map((i) => i.variantId === id ? { ...i, [key]: value } : i));
  }
  async function save(event) {
    event.preventDefault(); if (viewing || busy) return; setError('');
    if (!form.title.trim() || !form.items.length) return setError('Cần tên chương trình và ít nhất một biến thể.');
    if (Date.parse(form.endTime) <= Date.parse(form.startTime)) return setError('Kết thúc phải sau bắt đầu.');
    if (form.items.some((i) => Number(i.flashSalePrice) >= i.regularPrice))
      return setError('Giá ưu đãi phải nhỏ hơn giá bán thường.');
    const payload = { title: form.title.trim(), startTime: form.startTime, endTime: form.endTime,
      items: form.items.map(({ variantId, flashSalePrice, quantityLimit }) => ({ variantId, flashSalePrice, quantityLimit })) };
    setBusy(true);
    try {
      const res = form.id ? await flashSaleApi.update(form.id, payload) : await flashSaleApi.create(payload);
      navigate('/flash-sales'); setNotice(res.message); reload();
    } catch (err) { setError(errorText(err)); }
    finally { setBusy(false); }
  }
  async function changeStatus(sale) {
    const reactivating = sale.status === 'CANCELLED';
    const action = reactivating ? 'Kích hoạt lại' : 'Vô hiệu hóa';
    if (!window.confirm(`${action} chương trình "${sale.title}"?`)) return;
    setBusy(true); setError(''); setNotice('');
    try {
      const res = reactivating ? await flashSaleApi.reactivate(sale.id) : await flashSaleApi.cancel(sale.id);
      setNotice(res.message); reload();
    }
    catch (err) { setError(errorText(err)); }
    finally { setBusy(false); }
  }
  async function extend(event) {
    event.preventDefault(); if (busy) return;
    if (!Number.isFinite(Date.parse(newEnd)) || Date.parse(newEnd) <= Math.max(Date.now(), Date.parse(renew.endTime))) return setError('Thời hạn mới phải sau hiện tại và thời hạn cũ.');
    setBusy(true); setError('');
    try { await flashSaleApi.update(renew.id, { title: renew.title, startTime: new Date(Date.parse(renew.endTime) < Date.now() ? Date.now() : Date.parse(renew.startTime)).toLocaleString('sv-SE').replace(' ', 'T'), endTime: newEnd, items: renew.items.map(({variantId, flashSalePrice, quantityLimit}) => ({variantId, flashSalePrice, quantityLimit})) }); setRenew(null); setNotice('Gia hạn thành công.'); reload(); }
    catch (err) { setError(errorText(err)); } finally { setBusy(false); }
  }
  return <AdminLayout title="Quản lý Flash Sale">{!formPage && <div className="panel-card">
    <div className="panel-header"><h2>Flash Sale ({rows.length})</h2><div>
      <button className="btn-secondary" disabled={busy || loading} onClick={reload}>Tải lại</button>
      <button className="btn-primary" disabled={busy || loading} onClick={() => edit(blank)}><Plus size={16} /> Thêm Flash Sale</button>
    </div></div>
    {notice && <p role="status">{notice}</p>}
    {expiredCount > 0 && <p role="status" style={{ background: '#fff4db', color: '#854d0e', padding: 12, borderRadius: 8 }}>Có {expiredCount} Flash Sale đã hết hạn. Chọn Gia hạn để đặt thời hạn mới.</p>}
    {renew && <form onSubmit={extend} style={{ padding: 16, border: '1px solid #ddd', borderRadius: 8, marginBottom: 16 }}>
      <h3>Gia hạn {renew.title}</h3><p>Thời hạn cũ: {renew.endTime.replace('T', ' ')}</p>
      <label className="form-group">Thời hạn mới<input type="datetime-local" required value={newEnd} onChange={e => setNewEnd(e.target.value)} /></label>
      <button type="button" className="btn-secondary" disabled={busy} onClick={() => setRenew(null)}>Hủy</button> <button className="btn-primary" disabled={busy}>Xác nhận gia hạn</button>
    </form>}

    {error && !form && <p className="error-banner" role="alert">{error}</p>}
    {loading ? <p>Đang tải chương trình…</p> : !rows.length ? !error && <p>Chưa có Flash Sale.</p> :
      <div style={{ overflowX: 'auto' }}><table className="data-table"><thead><tr>
        <th>Chương trình</th><th>Thời gian</th><th>Biến thể</th><th>Trạng thái</th><th>Thao tác</th>
      </tr></thead><tbody>{rows.map((s) => {
        const ended = s.status === 'ENDED' || (expired(s) && s.status !== 'CANCELLED');
        const cancelled = s.status === 'CANCELLED';
        const action = cancelled ? 'Kích hoạt lại' : 'Vô hiệu hóa';
        return <tr key={s.id}><td>{s.title}</td><td>{s.startTime.replace('T', ' ')}<br />{s.endTime.replace('T', ' ')}</td>
          <td><details><summary>{s.items.length} biến thể</summary>{s.items.map((i) => <p key={i.variantId}>
            {i.productName} · {i.sku} · {money(i.flashSalePrice)} · đã bán {i.soldQuantity}/{i.quantityLimit}
          </p>)}</details></td><td>{ended ? labels.ENDED : labels[s.status]}</td><td>
            {expired(s) && <button className="btn-secondary" disabled={busy} onClick={() => openRenew(s)}>Gia hạn</button>}
            <button className="btn-secondary" onClick={() => navigate(`/flash-sales/${s.id}`)}>Chi tiết</button><button className="icon-action-btn" disabled={busy || ended} title="Chỉnh sửa" aria-label={`Sửa ${s.title}`} onClick={() => edit(s)}><Pencil size={16} /></button>
            {!ended && <button className={cancelled ? 'icon-action-btn' : 'icon-action-btn danger'} disabled={busy}
              title={action} aria-label={`${action} ${s.title}`} onClick={() => changeStatus(s)}>
              {cancelled ? <Play size={16} /> : <Ban size={16} />}
            </button>}
          </td></tr>;
      })}</tbody></table></div>}
  </div>}
  {formPage && !form && <p>{loading ? "Đang tải…" : error || "Không tìm thấy Flash Sale"}</p>}
  {formPage && form && <div className="panel-card">
    <h3 id="sale-title">{viewing ? "Chi tiết Flash Sale" : form.id ? 'Cập nhật Flash Sale' : 'Thêm Flash Sale'}</h3>
    {error && <p role="alert" className="error-banner">{error}</p>}
    <form onSubmit={save}><fieldset disabled={busy || viewing} style={{ display: 'grid', gap: 12, border: 0 }}>
      <label className="form-group">Tên chương trình<input required maxLength={255} value={form.title} onChange={(e) => field('title', e.target.value)} /></label>
      <label className="form-group">Bắt đầu<input required type="datetime-local" step="any" value={form.startTime} onChange={(e) => field('startTime', e.target.value)} /></label>
      <label className="form-group">Kết thúc<input required type="datetime-local" step="any" value={form.endTime} onChange={(e) => field('endTime', e.target.value)} /></label>
      {!viewing && <VariantPicker items={form.items} onAdd={(item) => field('items', [...form.items, item])} />}
      {form.items.map((i) => <fieldset key={i.variantId}><legend>{i.productName} · {i.variantName} · {i.sku}</legend>
        <p>Giá bán thường {money(i.regularPrice)} · Đã bán {i.soldQuantity}{i.stockQuantity != null && ` · Tồn kho ${i.stockQuantity}`}</p>
        <label className="form-group">Giá Flash Sale (VNĐ)<input required type="number" step=".01" min=".01" value={i.flashSalePrice}
          onChange={(e) => itemField(i.variantId, 'flashSalePrice', e.target.value)} /></label>
        <label className="form-group">Số lượng giới hạn<input required type="number" min={Math.max(1, i.soldQuantity)} max={i.stockQuantity == null ? 2147483647 : i.stockQuantity + i.soldQuantity} step="1" value={i.quantityLimit}
          onChange={(e) => itemField(i.variantId, 'quantityLimit', e.target.value)} /></label>
        <button type="button" className="btn-secondary" disabled={i.soldQuantity > 0}
          onClick={() => field('items', form.items.filter((v) => v.variantId !== i.variantId))}>Bỏ biến thể</button>
      </fieldset>)}
      </fieldset><div className="panel-header"><button className="btn-secondary" type="button" onClick={() => edit(null)}>Quay lại</button>
        {!viewing && <button className="btn-primary" disabled={busy}>{busy ? 'Đang lưu…' : 'Lưu chương trình'}</button>}</div></form>
  </div>}
  </AdminLayout>;
}
