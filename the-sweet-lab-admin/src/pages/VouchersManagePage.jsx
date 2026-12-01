import { useNavigate, useParams, useLocation } from 'react-router-dom';
import { useEffect, useState } from 'react';
import { Ban, Play, Pencil, Plus, X } from 'lucide-react';
import { voucherApi } from '../api/voucherApi';
import AdminLayout from '../layouts/AdminLayout';

const emptyForm = {
  code: '', title: '', discountType: 'PERCENTAGE', discountValue: '', maxDiscountAmount: '',
  minOrderAmount: '', startDate: '', endDate: '', usageLimit: '', enabled: true,
};
const statusNames = {
  DISABLED: 'Đã tắt', UPCOMING: 'Chưa bắt đầu', EXPIRED: 'Hết hạn',
  EXHAUSTED: 'Hết lượt', ACTIVE: 'Đang hoạt động',
};
const money = (value) => Number(value).toLocaleString('vi-VN') + ' ₫';
const dateLabel = (value) => value.replace('T', ' ');
const maxMoney = '9999999999999.99';

function apiError(error) {
  const response = error.response?.data;
  if (response?.errors) return Object.values(response.errors).join('. ');
  return response?.message || 'Không kết nối được với máy chủ. Vui lòng thử lại.';
}

export default function VouchersManagePage() {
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
  const expired = row => Date.parse(row.endDate) <= now;
  const expiredCount = rows.filter(expired).length;
  function openRenew(row) { setRenew(row); setNewEnd(''); setError(''); setNotice(''); }

  const [loading, setLoading] = useState(true);
  const [saving, setSaving] = useState(false);
  const [form, setForm] = useState(null);
  const [error, setError] = useState('');
  const [notice, setNotice] = useState('');
  const [loadAttempt, setLoadAttempt] = useState(0);

  useEffect(() => {
    let current = true;
    voucherApi.list().then(({ data }) => {
      if (current) setRows(data);
    }).catch((err) => {
      if (current) setError(apiError(err));
    }).finally(() => {
      if (current) setLoading(false);
    });
    return () => { current = false; };
  }, [loadAttempt]);

  useEffect(() => {
    if (!formPage) { setForm(null); return; }
    if (creating) { setForm(emptyForm); return; }
    if (!loading) {
      const row = rows.find((v) => String(v.id) === id);
      setForm(row ? { ...row, maxDiscountAmount: row.maxDiscountAmount ?? '', minOrderAmount: row.minOrderAmount ?? '' } : null);
    }
  }, [formPage, creating, id, rows, loading]);
  function open(row) {
    setError('');
    setNotice('');
    navigate(row.id ? `/vouchers/${row.id}/edit` : '/vouchers/new');
  }

  function change(field, value) {
    setForm((old) => ({ ...old, [field]: value }));
  }

  function closeForm() {
    setError('');
    navigate('/vouchers');
  }

  function reload() {
    setError('');
    setLoading(true);
    setLoadAttempt((attempt) => attempt + 1);
  }

  async function save(event) {
    event.preventDefault();
    if (viewing || saving) return;
    setError('');
    if (!form.code.trim() || !form.title.trim()) return setError('Vui lòng nhập mã và tên voucher.');
    if (new Date(form.endDate) <= new Date(form.startDate)) return setError('Ngày kết thúc phải sau ngày bắt đầu.');
    const payload = {
      code: form.code.trim(), title: form.title.trim(), discountType: form.discountType,
      discountValue: form.discountValue, startDate: form.startDate, endDate: form.endDate,
      usageLimit: Number(form.usageLimit), enabled: form.enabled,
      minOrderAmount: form.minOrderAmount === '' ? null : form.minOrderAmount,
      maxDiscountAmount: form.discountType === 'PERCENTAGE' && form.maxDiscountAmount !== '' ? form.maxDiscountAmount : null,
    };
    setSaving(true);
    try {
      const { data, message } = form.id ? await voucherApi.update(form.id, payload) : await voucherApi.create(payload);
      setRows((old) => form.id ? old.map((v) => v.id === data.id ? data : v) : [data, ...old]);
      navigate('/vouchers');
      setNotice(message);
    } catch (err) {
      setError(apiError(err));
    } finally {
      setSaving(false);
    }
  }

  async function toggle(row) {
    if (!window.confirm(`${row.enabled ? "Vô hiệu hóa" : "Kích hoạt lại"} voucher ${row.code}?`)) return;
    setError('');
    setNotice('');
    setSaving(true);
    try {
      const { message } = await voucherApi.setEnabled(row.id, !row.enabled);
      reload();
      setNotice(message);
    } catch (err) {
      setError(apiError(err));
    } finally {
      setSaving(false);
    }
  }

  function field(key, label, props = {}) {
    return (
      <label className="form-group">{label}
        <input required {...props} value={form[key]} onChange={(e) => change(key, e.target.value)} />
      </label>
    );
  }

  async function extend(event) {
    event.preventDefault(); if (saving) return;
    if (!Number.isFinite(Date.parse(newEnd)) || Date.parse(newEnd) <= Math.max(Date.now(), Date.parse(renew.endDate))) return setError('Thời hạn mới phải sau hiện tại và thời hạn cũ.');
    setSaving(true); setError('');
    try { await voucherApi.update(renew.id, { code: renew.code, title: renew.title, discountType: renew.discountType, discountValue: renew.discountValue, maxDiscountAmount: renew.maxDiscountAmount, minOrderAmount: renew.minOrderAmount, startDate: renew.startDate, endDate: newEnd, usageLimit: renew.usageLimit, enabled: renew.enabled }); setRenew(null); setNotice('Gia hạn thành công.'); reload(); }
    catch (err) { setError(apiError(err)); } finally { setSaving(false); }
  }
  return (
    <AdminLayout title="Quản lý voucher">
      {!formPage && <div className="panel-card">
        <div className="panel-header">
          <h2>Voucher ({rows.length})</h2>
          <div style={{ display: 'flex', gap: 8 }}>
            <button className="btn-secondary" disabled={saving || loading} onClick={reload}>Tải lại</button>
            <button className="btn-primary" disabled={saving || loading} onClick={() => open(emptyForm)}><Plus size={16} /> Thêm voucher</button>
          </div>
        </div>
        {notice && <p role="status">{notice}</p>}
    {expiredCount > 0 && <p role="status" style={{ background: '#fff4db', color: '#854d0e', padding: 12, borderRadius: 8 }}>Có {expiredCount} voucher đã hết hạn. Chọn Gia hạn để đặt thời hạn mới.</p>}
    {renew && <form onSubmit={extend} style={{ padding: 16, border: '1px solid #ddd', borderRadius: 8, marginBottom: 16 }}>
      <h3>Gia hạn {renew.title}</h3><p>Thời hạn cũ: {renew.endDate.replace('T', ' ')}</p>
      <label className="form-group">Thời hạn mới<input type="datetime-local" required value={newEnd} onChange={e => setNewEnd(e.target.value)} /></label>
      <button type="button" className="btn-secondary" disabled={saving} onClick={() => setRenew(null)}>Hủy</button> <button className="btn-primary" disabled={saving}>Xác nhận gia hạn</button>
    </form>}

        {error && !form && <div className="error-banner" role="alert">{error}</div>}
        {loading ? <p role="status">Đang tải voucher…</p> : !rows.length ? (
          !error && <p>Chưa có voucher.</p>
        ) : <div style={{ overflowX: 'auto' }}>
          <table className="data-table">
            <thead><tr><th>Mã / Tên</th><th>Mức giảm</th><th>Thời hạn</th><th>Đã dùng / Giới hạn</th><th>Trạng thái</th><th>Thao tác</th></tr></thead>
            <tbody>{rows.map((v) => <tr key={v.id}>
              <td><strong>{v.code}</strong><br />{v.title}</td>
              <td>{v.discountType === 'PERCENTAGE' ? v.discountValue + '%' : money(v.discountValue)}
                {v.maxDiscountAmount != null && <div>Tối đa {money(v.maxDiscountAmount)}</div>}
                {v.minOrderAmount != null && <div>Đơn từ {money(v.minOrderAmount)}</div>}
              </td>
              <td>{dateLabel(v.startDate)}<br />{dateLabel(v.endDate)}</td>
              <td>{v.usedCount} / {v.usageLimit}</td><td>{v.enabled && expired(v) ? statusNames.EXPIRED : statusNames[v.status]}</td>
              <td>{expired(v) && <button className="btn-secondary" disabled={saving} onClick={() => openRenew(v)}>Gia hạn</button>}<button className="btn-secondary" onClick={() => navigate(`/vouchers/${v.id}`)}>Chi tiết</button><button className="icon-action-btn" aria-label={`Sửa ${v.code}`} disabled={saving || expired(v)} title={expired(v) ? 'Voucher đã hết hạn, không thể chỉnh sửa' : undefined} onClick={() => open(v)}><Pencil size={15} /></button>
                <button type="button" className={v.enabled ? 'icon-action-btn danger' : 'icon-action-btn'} style={{ width: 'auto', padding: '0 10px', gap: 6, ...(v.enabled ? {} : { color: '#087f5b' }) }} title={v.enabled ? 'Vô hiệu hóa' : 'Kích hoạt lại'} aria-label={`${v.enabled ? 'Vô hiệu hóa' : 'Kích hoạt lại'} ${v.code}`} disabled={saving} onClick={() => toggle(v)}>{v.enabled ? <Ban size={15} /> : <Play size={15} />}{v.enabled ? 'Vô hiệu hóa' : 'Kích hoạt lại'}</button></td>
            </tr>)}</tbody>
          </table>
        </div>}
      </div>}
      {formPage && !form && <p>{loading ? "Đang tải…" : error || "Không tìm thấy voucher"}</p>}
      {formPage && form && <div className="panel-card">
        <div className="panel-header"><h3 id="voucher-title">{viewing ? 'Chi tiết voucher' : form.id ? 'Cập nhật voucher' : 'Thêm voucher'}</h3>
          <button className="icon-action-btn" disabled={saving} aria-label="Đóng" onClick={closeForm}><X size={18} /></button></div>
        {error && <div className="error-banner" role="alert">{error}</div>}
        <form onSubmit={save}><fieldset disabled={viewing || saving || (Boolean(form.id) && expired(form))} style={{ display: "grid", gap: 12, border: 0 }}>
          {field('code', 'Mã voucher', { maxLength: 255 })}
          {field('title', 'Tên voucher', { maxLength: 255 })}
          <label className="form-group">Loại giảm
            <select value={form.discountType} onChange={(e) => change('discountType', e.target.value)}>
              <option value="PERCENTAGE">Phần trăm</option><option value="FIXED_AMOUNT">Số tiền cố định</option>
            </select>
          </label>
          {field('discountValue', form.discountType === 'PERCENTAGE' ? 'Mức giảm (%)' : 'Mức giảm (VNĐ)',
            { type: 'number', min: '0.01', step: '0.01', max: form.discountType === 'PERCENTAGE' ? 100 : maxMoney })}
          {form.discountType === 'PERCENTAGE' && field('maxDiscountAmount', 'Giảm tối đa (VNĐ, tùy chọn)', { type: 'number', min: 0, step: '0.01', max: maxMoney, required: false })}
          {form.discountType === 'PERCENTAGE' && <small>Số tiền tối đa khách hàng được giảm. Để trống nếu không giới hạn.</small>}
          {field('minOrderAmount', 'Giá trị đơn tối thiểu (VNĐ, tùy chọn)', { type: 'number', min: 0, step: '0.01', max: maxMoney, required: false })}
          {field('startDate', 'Bắt đầu', { type: 'datetime-local', step: 'any' })}
          {field('endDate', 'Kết thúc', { type: 'datetime-local', step: 'any' })}
          {field('usageLimit', 'Giới hạn lượt dùng', { type: 'number', min: Math.max(1, form.usedCount || 0), max: 2147483647, step: 1 })}
          <label><input type="checkbox" checked={form.enabled} onChange={(e) => change('enabled', e.target.checked)} /> Cho phép sử dụng</label>
          <p>Giảm {form.discountType === "PERCENTAGE" ? `${form.discountValue}%` : money(form.discountValue)}{form.discountType === "PERCENTAGE" && form.maxDiscountAmount !== "" ? `, tối đa ${money(form.maxDiscountAmount)}` : ""} cho đơn từ {money(form.minOrderAmount || 0)}.</p>
          </fieldset>
          {form.id && <p>Đã dùng: {form.usedCount}/{form.usageLimit} · {statusNames[form.status]}</p>}
          <div className="panel-header">
            <button type="button" className="btn-secondary" disabled={saving} onClick={closeForm}>Hủy</button>
            {viewing
              ? (!expired(form) && <button type="button" className="btn-primary" onClick={() => navigate(`/vouchers/${form.id}/edit`)}>Chỉnh sửa</button>)
              : (!(Boolean(form.id) && expired(form)) && <button className="btn-primary" disabled={saving}>{saving ? 'Đang lưu…' : 'Lưu voucher'}</button>)}
          </div>
        </form>
      </div>}
    </AdminLayout>
  );
}
