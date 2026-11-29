import { useEffect, useState } from 'react';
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

function VariantPicker({ items, onAdd }) {
  const [keyword, setKeyword] = useState('');
  const [page, setPage] = useState(0);
  const [catalog, setCatalog] = useState(null);
  const [productId, setProductId] = useState('');
  const [product, setProduct] = useState(null);
  const [error, setError] = useState('');
  const [attempt, setAttempt] = useState(0);
  useEffect(() => {
    let current = true;
    const timer = setTimeout(() => {
      adminApi.getProducts({ keyword, page, size: 20 }).then(({ data }) => {
        if (current) setCatalog(data);
      }).catch((err) => { if (current) setError(errorText(err)); });
    }, 200);
    return () => { current = false; clearTimeout(timer); };
  }, [keyword, page, attempt]);
  useEffect(() => {
    if (!productId) return;
    let current = true;
    adminApi.getProductById(productId).then(({ data }) => {
      if (current) setProduct(data);
    }).catch((err) => { if (current) setError(errorText(err)); });
    return () => { current = false; };
  }, [productId, attempt]);
  function resetSelection() {
    setProductId(''); setProduct(null); setCatalog(null); setError('');
  }
  const availableVariants = product?.variants.filter((v) => (v.active ?? v.isActive) && v.stockQuantity > 0) || [];
  return <fieldset><legend>Chọn biến thể</legend>
    <label className="form-group">Tìm sản phẩm
      <input value={keyword} onChange={(e) => { resetSelection(); setKeyword(e.target.value); setPage(0); }} />
    </label>
    <label className="form-group">Sản phẩm
      <select value={productId} onChange={(e) => { setProduct(null); setError(''); setProductId(e.target.value); }}>
        <option value="">{catalog ? 'Chọn sản phẩm' : 'Đang tải…'}</option>
        {catalog?.content.map((p) => <option key={p.id} value={p.id}>{p.name}</option>)}
      </select>
    </label>
    {catalog?.totalPages > 1 && <div>
      <button type="button" disabled={!page} onClick={() => { resetSelection(); setPage(page - 1); }}>Trước</button>
      <span> {page + 1}/{catalog.totalPages} </span>
      <button type="button" disabled={catalog.last} onClick={() => { resetSelection(); setPage(page + 1); }}>Sau</button>
    </div>}
    {productId && !product && !error && <p>Đang tải biến thể…</p>}
    {product && <div>{availableVariants.map((v) =>
      <button key={v.id} type="button" className="btn-secondary" disabled={items.some((i) => i.variantId === v.id)}
        onClick={() => onAdd({ variantId: v.id, productName: product.name, variantName: v.name, sku: v.sku,
          regularPrice: v.price, flashSalePrice: '', quantityLimit: 1, soldQuantity: 0 })}>
        <Plus size={14} />{v.name} · {v.sku} · {money(v.price)} · tồn {v.stockQuantity}
      </button>)}
      {!availableVariants.length && <p>Không còn biến thể đang bán có tồn kho.</p>}
    </div>}
    {error && <p role="alert">{error} <button type="button" onClick={() => { setError(''); setAttempt(attempt + 1); }}>Thử lại</button></p>}
  </fieldset>;
}

export default function FlashSalesManagePage() {
  const [rows, setRows] = useState([]);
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
  function reload() { setError(''); setLoading(true); setAttempt((n) => n + 1); }
  function edit(value) { setError(''); setNotice(''); setForm(value); }
  function field(key, value) { setForm((f) => ({ ...f, [key]: value })); }
  function itemField(id, key, value) {
    field('items', form.items.map((i) => i.variantId === id ? { ...i, [key]: value } : i));
  }
  async function save(event) {
    event.preventDefault(); setError('');
    if (!form.title.trim() || !form.items.length) return setError('Cần tên chương trình và ít nhất một biến thể.');
    if (Date.parse(form.endTime) <= Date.parse(form.startTime)) return setError('Kết thúc phải sau bắt đầu.');
    if (form.items.some((i) => Number(i.flashSalePrice) >= i.regularPrice))
      return setError('Giá ưu đãi phải nhỏ hơn giá bán thường.');
    const payload = { title: form.title.trim(), startTime: form.startTime, endTime: form.endTime,
      items: form.items.map(({ variantId, flashSalePrice, quantityLimit }) => ({ variantId, flashSalePrice, quantityLimit })) };
    setBusy(true);
    try {
      const res = form.id ? await flashSaleApi.update(form.id, payload) : await flashSaleApi.create(payload);
      setForm(null); setNotice(res.message); reload();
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
  return <AdminLayout title="Quản lý Flash Sale"><div className="panel-card">
    <div className="panel-header"><h2>Flash Sale ({rows.length})</h2><div>
      <button className="btn-secondary" disabled={busy || loading} onClick={reload}>Tải lại</button>
      <button className="btn-primary" disabled={busy || loading} onClick={() => edit(blank)}><Plus size={16} /> Thêm Flash Sale</button>
    </div></div>
    {notice && <p role="status">{notice}</p>}
    {error && !form && <p className="error-banner" role="alert">{error}</p>}
    {loading ? <p>Đang tải chương trình…</p> : !rows.length ? !error && <p>Chưa có Flash Sale.</p> :
      <div style={{ overflowX: 'auto' }}><table className="data-table"><thead><tr>
        <th>Chương trình</th><th>Thời gian</th><th>Biến thể</th><th>Trạng thái</th><th>Thao tác</th>
      </tr></thead><tbody>{rows.map((s) => {
        const ended = s.status === 'ENDED';
        const cancelled = s.status === 'CANCELLED';
        const action = cancelled ? 'Kích hoạt lại' : 'Vô hiệu hóa';
        return <tr key={s.id}><td>{s.title}</td><td>{s.startTime.replace('T', ' ')}<br />{s.endTime.replace('T', ' ')}</td>
          <td><details><summary>{s.items.length} biến thể</summary>{s.items.map((i) => <p key={i.variantId}>
            {i.productName} · {i.sku} · {money(i.flashSalePrice)} · đã bán {i.soldQuantity}/{i.quantityLimit}
          </p>)}</details></td><td>{labels[s.status]}</td><td>
            <button className="icon-action-btn" disabled={busy || ended} title="Chỉnh sửa" aria-label={`Sửa ${s.title}`} onClick={() => edit(s)}><Pencil size={16} /></button>
            {!ended && <button className={cancelled ? 'icon-action-btn' : 'icon-action-btn danger'} disabled={busy}
              title={action} aria-label={`${action} ${s.title}`} onClick={() => changeStatus(s)}>
              {cancelled ? <Play size={16} /> : <Ban size={16} />}
            </button>}
          </td></tr>;
      })}</tbody></table></div>}
  </div>
  {form && <div className="modal-backdrop"><div className="modal-card" role="dialog" aria-modal="true" aria-labelledby="sale-title"
    style={{ maxWidth: 680, maxHeight: '90vh', overflowY: 'auto' }}>
    <h3 id="sale-title">{form.id ? 'Cập nhật Flash Sale' : 'Thêm Flash Sale'}</h3>
    {error && <p role="alert" className="error-banner">{error}</p>}
    <form onSubmit={save}><fieldset disabled={busy} style={{ display: 'grid', gap: 12, border: 0 }}>
      <label className="form-group">Tên chương trình<input required maxLength={255} value={form.title} onChange={(e) => field('title', e.target.value)} /></label>
      <label className="form-group">Bắt đầu<input required type="datetime-local" step="any" value={form.startTime} onChange={(e) => field('startTime', e.target.value)} /></label>
      <label className="form-group">Kết thúc<input required type="datetime-local" step="any" value={form.endTime} onChange={(e) => field('endTime', e.target.value)} /></label>
      <VariantPicker items={form.items} onAdd={(item) => field('items', [...form.items, item])} />
      {form.items.map((i) => <fieldset key={i.variantId}><legend>{i.productName} · {i.variantName} · {i.sku}</legend>
        <p>Giá bán thường {money(i.regularPrice)} · Đã bán {i.soldQuantity}</p>
        <label className="form-group">Giá Flash Sale (VNĐ)<input required type="number" step=".01" min=".01" value={i.flashSalePrice}
          onChange={(e) => itemField(i.variantId, 'flashSalePrice', e.target.value)} /></label>
        <label className="form-group">Số lượng giới hạn<input required type="number" min={Math.max(1, i.soldQuantity)} max="2147483647" step="1" value={i.quantityLimit}
          onChange={(e) => itemField(i.variantId, 'quantityLimit', e.target.value)} /></label>
        <button type="button" className="btn-secondary" disabled={i.soldQuantity > 0}
          onClick={() => field('items', form.items.filter((v) => v.variantId !== i.variantId))}>Bỏ biến thể</button>
      </fieldset>)}
      <div className="modal-footer"><button className="btn-secondary" type="button" onClick={() => edit(null)}>Hủy</button>
        <button className="btn-primary">{busy ? 'Đang lưu…' : 'Lưu chương trình'}</button></div>
    </fieldset></form>
  </div></div>}
  </AdminLayout>;
}
