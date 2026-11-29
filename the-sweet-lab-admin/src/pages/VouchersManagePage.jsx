import { useEffect, useState } from 'react';
import { Ban, Pencil, Plus, X } from 'lucide-react';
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
  const [rows, setRows] = useState([]);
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

  function open(row) {
    setError('');
    setNotice('');
    setForm({ ...row, maxDiscountAmount: row.maxDiscountAmount ?? '', minOrderAmount: row.minOrderAmount ?? '' });
  }

  function change(field, value) {
    setForm((old) => ({ ...old, [field]: value }));
  }

  function closeForm() {
    setError('');
    setForm(null);
  }

  function reload() {
    setError('');
    setLoading(true);
    setLoadAttempt((attempt) => attempt + 1);
  }

  async function save(event) {
    event.preventDefault();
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
      setForm(null);
      setNotice(message);
    } catch (err) {
      setError(apiError(err));
    } finally {
      setSaving(false);
    }
  }

  async function disable(row) {
    if (!window.confirm(`Vô hiệu hóa voucher ${row.code}?`)) return;
    setError('');
    setNotice('');
    setSaving(true);
    try {
      const { message } = await voucherApi.disable(row.id);
      setRows((old) => old.map((v) => v.id === row.id ? { ...v, enabled: false, status: 'DISABLED' } : v));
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

  return (
    <AdminLayout title="Quản lý voucher">
      <div className="panel-card">
        <div className="panel-header">
          <h2>Voucher ({rows.length})</h2>
          <div style={{ display: 'flex', gap: 8 }}>
            <button className="btn-secondary" disabled={saving || loading} onClick={reload}>Tải lại</button>
            <button className="btn-primary" disabled={saving || loading} onClick={() => open(emptyForm)}><Plus size={16} /> Thêm voucher</button>
          </div>
        </div>
        {notice && <p role="status">{notice}</p>}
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
              <td>{v.usedCount} / {v.usageLimit}</td><td>{statusNames[v.status]}</td>
              <td><button className="icon-action-btn" aria-label={`Sửa ${v.code}`} disabled={saving} onClick={() => open(v)}><Pencil size={15} /></button>
                <button className="icon-action-btn danger" aria-label={`Vô hiệu hóa ${v.code}`} disabled={saving || !v.enabled} onClick={() => disable(v)}><Ban size={15} /></button></td>
            </tr>)}</tbody>
          </table>
        </div>}
      </div>
      {form && <div className="modal-backdrop"><div className="modal-card" role="dialog" aria-modal="true" aria-labelledby="voucher-title" style={{ maxHeight: '90vh', overflowY: 'auto' }}>
        <div className="modal-header"><h3 id="voucher-title">{form.id ? 'Cập nhật voucher' : 'Thêm voucher'}</h3>
          <button className="icon-action-btn" disabled={saving} aria-label="Đóng" onClick={closeForm}><X size={18} /></button></div>
        {error && <div className="error-banner" role="alert">{error}</div>}
        <form onSubmit={save} style={{ display: 'grid', gap: '12px' }}>
          {field('code', 'Mã voucher', { maxLength: 255 })}
          {field('title', 'Tên voucher', { maxLength: 255 })}
          <label className="form-group">Loại giảm
            <select value={form.discountType} onChange={(e) => change('discountType', e.target.value)}>
              <option value="PERCENTAGE">Phần trăm</option><option value="FIXED_AMOUNT">Số tiền cố định</option>
            </select>
          </label>
          {field('discountValue', form.discountType === 'PERCENTAGE' ? 'Mức giảm (%)' : 'Mức giảm (VNĐ)',
            { type: 'number', min: '0.01', step: '0.01', max: form.discountType === 'PERCENTAGE' ? 100 : maxMoney })}
          {form.discountType === 'PERCENTAGE' && field('maxDiscountAmount', 'Trần giảm (VNĐ, tùy chọn)', { type: 'number', min: 0, step: '0.01', max: maxMoney, required: false })}
          {field('minOrderAmount', 'Giá trị đơn tối thiểu (VNĐ, tùy chọn)', { type: 'number', min: 0, step: '0.01', max: maxMoney, required: false })}
          {field('startDate', 'Bắt đầu', { type: 'datetime-local', step: 'any' })}
          {field('endDate', 'Kết thúc', { type: 'datetime-local', step: 'any' })}
          {field('usageLimit', 'Giới hạn lượt dùng', { type: 'number', min: Math.max(1, form.usedCount || 0), max: 2147483647, step: 1 })}
          <label><input type="checkbox" checked={form.enabled} onChange={(e) => change('enabled', e.target.checked)} /> Cho phép sử dụng</label>
          <div className="modal-footer">
            <button type="button" className="btn-secondary" disabled={saving} onClick={closeForm}>Hủy</button>
            <button className="btn-primary" disabled={saving}>{saving ? 'Đang lưu…' : 'Lưu voucher'}</button>
          </div>
        </form>
      </div></div>}
    </AdminLayout>
  );
}
