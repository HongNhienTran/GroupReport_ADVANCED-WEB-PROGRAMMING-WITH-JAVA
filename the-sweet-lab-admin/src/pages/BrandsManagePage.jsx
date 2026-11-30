import { useEffect, useState } from 'react';
import {
  ArrowRight,
  BarChart2,
  Building2,
  CircleDollarSign,
  Download,
  Eye,
  Globe,
  Layers,
  Package,
  Pencil,
  Plus,
  RefreshCw,
  Search,
  ShoppingCart,
  Trash2,
  Upload,
  X,
} from 'lucide-react';
import { adminApi } from '../api/adminApi';
import AdminLayout from '../layouts/AdminLayout';

const EMPTY_BRAND = { id: null, name: '', slug: '', logoUrl: '', country: 'Việt Nam' };

function formatCurrency(amount) {
  if (amount == null) return '0đ';
  return `${new Intl.NumberFormat('vi-VN').format(Math.round(Number(amount)))}đ`;
}

function toIsoLocalDateTime(daysAgo) {
  const d = new Date();
  d.setDate(d.getDate() - daysAgo);
  d.setHours(0, 0, 0, 0);
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(
    d.getHours()
  )}:${pad(d.getMinutes())}:${pad(d.getSeconds())}`;
}

function BrandsManagePage() {
  const [brands, setBrands] = useState([]);
  const [loading, setLoading] = useState(true);
  const [range, setRange] = useState('30');
  const [keyword, setKeyword] = useState('');
  const [countryFilter, setCountryFilter] = useState('');
  const [sortBy, setSortBy] = useState('revenue'); // 'revenue' | 'sold' | 'products' | 'stock'

  // Modal Thêm/Sửa Brand
  const [modalOpen, setModalOpen] = useState(false);
  const [form, setForm] = useState(EMPTY_BRAND);
  const [uploading, setUploading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  // Drawer / Modal Phân tích chi tiết nhãn hàng (Brand Analytics Detail)
  const [selectedBrandAnalytics, setSelectedBrandAnalytics] = useState(null);
  const [analyticsLoading, setAnalyticsLoading] = useState(false);

  const loadBrandPerformance = async (selectedRange = range) => {
    setLoading(true);
    try {
      const params = {};
      if (selectedRange !== 'all') {
        params.fromDate = toIsoLocalDateTime(Number(selectedRange));
      }
      const res = await adminApi.getBrandPerformance(params);
      setBrands(res.data || []);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadBrandPerformance(range);
  }, [range]);

  const handleLogoUpload = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setUploading(true);
    setError('');
    try {
      const res = await adminApi.uploadImage(file, 'the-sweet-lab/brands');
      setForm((prev) => ({ ...prev, logoUrl: res.data.url }));
    } catch (err) {
      setError(err.response?.data?.message || 'Upload logo thất bại');
    } finally {
      setUploading(false);
    }
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      const payload = {
        name: form.name,
        slug: form.slug,
        logoUrl: form.logoUrl,
        country: form.country,
      };
      if (form.id) {
        await adminApi.updateBrand(form.id, payload);
      } else {
        await adminApi.createBrand(payload);
      }
      setModalOpen(false);
      loadBrandPerformance(range);
    } catch (err) {
      setError(err.response?.data?.message || 'Lưu nhãn hàng thất bại');
    } finally {
      setSaving(false);
    }
  };

  const handleDelete = async (brand) => {
    if (brand.totalProducts > 0) {
      alert(`Không thể xóa nhãn hàng "${brand.name}" vì đang có ${brand.totalProducts} sản phẩm liên kết.`);
      return;
    }
    if (!window.confirm(`Xác nhận xóa nhãn hàng "${brand.name}"?`)) return;
    try {
      await adminApi.deleteBrand(brand.id);
      loadBrandPerformance(range);
    } catch (err) {
      alert(err.response?.data?.message || 'Không thể xóa nhãn hàng');
    }
  };

  // Mở Drawer phân tích chi tiết sản phẩm thuộc nhãn hàng
  const handleOpenAnalytics = async (brandId) => {
    setAnalyticsLoading(true);
    try {
      const params = {};
      if (range !== 'all') {
        params.fromDate = toIsoLocalDateTime(Number(range));
      }
      const res = await adminApi.getBrandDetailAnalytics(brandId, params);
      setSelectedBrandAnalytics(res.data);
    } catch (err) {
      alert(err.response?.data?.message || 'Không thể tải phân tích nhãn hàng');
    } finally {
      setAnalyticsLoading(false);
    }
  };

  // Lọc và sắp xếp client-side theo keyword, country & sortBy
  const filteredBrands = brands
    .filter((b) => {
      const kw = keyword.trim().toLowerCase();
      const matchKw = !kw || b.name.toLowerCase().includes(kw) || b.slug.toLowerCase().includes(kw);
      const matchCountry = !countryFilter || b.country === countryFilter;
      return matchKw && matchCountry;
    })
    .sort((a, b) => {
      if (sortBy === 'sold') return b.totalSold - a.totalSold;
      if (sortBy === 'products') return b.totalProducts - a.totalProducts;
      if (sortBy === 'stock') return b.totalStock - a.totalStock;
      return (b.totalRevenue || 0) - (a.totalRevenue || 0);
    });

  // Xuất file CSV báo cáo hiệu quả nhãn hàng
  const handleExportCsv = () => {
    if (filteredBrands.length === 0) {
      alert('Không có dữ liệu để xuất file CSV');
      return;
    }
    const headers = [
      'Hang',
      'Ten Nhan Hang',
      'Slug',
      'Quoc Gia',
      'Tong San Pham',
      'Dang Ban',
      'Tam An',
      'Tong Ton Kho',
      'So Luong Da Ban',
      'Doanh Thu (VND)',
      'Ty Le Dong Gop (%)',
    ];

    const rows = filteredBrands.map((b, idx) => [
      idx + 1,
      `"${b.name.replace(/"/g, '""')}"`,
      `"${b.slug}"`,
      `"${b.country || ''}"`,
      b.totalProducts,
      b.activeProducts,
      b.inactiveProducts,
      b.totalStock,
      b.totalSold,
      Math.round(b.totalRevenue || 0),
      b.revenueSharePercent,
    ]);

    const csvContent = '\uFEFF' + [headers.join(','), ...rows.map((r) => r.join(','))].join('\r\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.setAttribute('href', url);
    link.setAttribute('download', `Bao_cao_nhan_hang_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  // Tổng hợp KPI nhãn hàng
  const totalFloorRev = brands.reduce((sum, b) => sum + Number(b.totalRevenue || 0), 0);
  const totalFloorSold = brands.reduce((sum, b) => sum + Number(b.totalSold || 0), 0);
  const totalFloorStock = brands.reduce((sum, b) => sum + Number(b.totalStock || 0), 0);

  return (
    <AdminLayout title="Quản lý & Hiệu quả Nhãn hàng">
      {/* KPI Cards của Hệ sinh thái Nhãn hàng */}
      <div
        className="stats-grid"
        style={{
          gridTemplateColumns: 'repeat(auto-fit, minmax(210px, 1fr))',
          marginBottom: '22px',
        }}
      >
        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng nhãn hàng đối tác</div>
            <div className="stat-value" style={{ fontSize: '24px' }}>
              {brands.length}
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Thương hiệu bánh kẹo healthy
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#eff6ff', color: '#2563eb' }}>
            <Building2 size={22} />
          </div>
        </div>

        <div className="stat-card">
          <div>
            <div className="stat-label">Doanh thu đối tác mang lại</div>
            <div className="stat-value" style={{ fontSize: '24px', color: 'var(--emerald)' }}>
              {formatCurrency(totalFloorRev)}
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Từ các đơn hàng thành công
            </div>
          </div>
          <div className="stat-icon">
            <CircleDollarSign size={22} />
          </div>
        </div>

        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng sản phẩm đã tiêu thụ</div>
            <div className="stat-value" style={{ fontSize: '24px', color: '#0284c7' }}>
              {totalFloorSold} <span style={{ fontSize: '13px', fontWeight: 600 }}>sp</span>
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Tổng lượng bán ra toàn sàn
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#f0f9ff', color: '#0284c7' }}>
            <ShoppingCart size={22} />
          </div>
        </div>

        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng tồn kho toàn sàn</div>
            <div className="stat-value" style={{ fontSize: '24px', color: '#d97706' }}>
              {totalFloorStock} <span style={{ fontSize: '13px', fontWeight: 600 }}>sp</span>
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Tất cả các biến thể quy cách
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#fffbeb', color: '#d97706' }}>
            <Package size={22} />
          </div>
        </div>
      </div>

      <div className="panel-card">
        {/* Panel Header */}
        <div
          className="panel-header"
          style={{
            display: 'flex',
            flexWrap: 'wrap',
            alignItems: 'center',
            justifyContent: 'space-between',
            gap: '12px',
          }}
        >
          <div>
            <h2>Hiệu suất & Xếp hạng Nhãn hàng ({filteredBrands.length})</h2>
            <p style={{ margin: '3px 0 0', fontSize: '12.5px', color: 'var(--slate)' }}>
              Thống kê năng lực kinh doanh, tỷ trọng doanh thu, sản lượng bán và hàng tồn kho theo từng thương hiệu.
            </p>
          </div>

          <div className="toolbar-group">
            <button
              type="button"
              className="btn-secondary"
              onClick={handleExportCsv}
              title="Xuất danh sách ra file Excel CSV"
            >
              <Download size={15} />
              <span>Xuất CSV</span>
            </button>
            <button
              type="button"
              className="btn-primary"
              onClick={() => {
                setError('');
                setForm(EMPTY_BRAND);
                setModalOpen(true);
              }}
            >
              <Plus size={16} />
              <span>Thêm nhãn hàng</span>
            </button>
          </div>
        </div>

        {/* Toolbar & Filter Bar */}
        <div
          style={{
            padding: '14px 20px',
            background: '#f8fafc',
            borderBottom: '1px solid var(--border)',
            display: 'flex',
            flexWrap: 'wrap',
            gap: '12px',
            alignItems: 'center',
            justifyContent: 'space-between',
          }}
        >
          <div style={{ display: 'flex', flexWrap: 'wrap', gap: '10px', alignItems: 'center' }}>
            <input
              type="text"
              className="search-input"
              style={{ width: '220px' }}
              placeholder="Tìm tên, slug nhãn hàng..."
              value={keyword}
              onChange={(e) => setKeyword(e.target.value)}
            />
            <select
              className="select-input"
              value={range}
              onChange={(e) => setRange(e.target.value)}
            >
              <option value="7">7 ngày qua</option>
              <option value="30">30 ngày qua</option>
              <option value="90">90 ngày qua</option>
              <option value="all">Toàn bộ thời gian</option>
            </select>
            <select
              className="select-input"
              value={countryFilter}
              onChange={(e) => setCountryFilter(e.target.value)}
            >
              <option value="">Tất cả quốc gia</option>
              <option value="Việt Nam">Việt Nam</option>
              <option value="Khác">Quốc tế</option>
            </select>
          </div>

          {/* Sắp xếp nhanh */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span style={{ fontSize: '12.5px', color: 'var(--slate)', fontWeight: 600 }}>Xếp theo:</span>
            <div
              style={{
                display: 'inline-flex',
                background: '#ffffff',
                border: '1px solid var(--border)',
                borderRadius: '8px',
                padding: '2px',
                gap: '2px',
              }}
            >
              {[
                { key: 'revenue', label: 'Doanh thu' },
                { key: 'sold', label: 'Lượng bán' },
                { key: 'products', label: 'Số sản phẩm' },
                { key: 'stock', label: 'Tồn kho' },
              ].map(({ key, label }) => {
                const isActive = sortBy === key;
                return (
                  <button
                    key={key}
                    type="button"
                    style={{
                      border: 'none',
                      outline: 'none',
                      padding: '5px 10px',
                      borderRadius: '6px',
                      fontSize: '12px',
                      fontWeight: 700,
                      cursor: 'pointer',
                      background: isActive ? 'var(--mint-bg)' : 'transparent',
                      color: isActive ? 'var(--emerald)' : 'var(--slate)',
                    }}
                    onClick={() => setSortBy(key)}
                  >
                    {label}
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        {loading ? (
          <div style={{ padding: '36px', textAlign: 'center', color: 'var(--slate)' }}>
            Đang tổng hợp số liệu nhãn hàng...
          </div>
        ) : (
          <table className="data-table">
            <thead>
              <tr>
                <th style={{ width: '56px' }}>Hạng</th>
                <th>Nhãn hàng</th>
                <th>Quốc gia</th>
                <th style={{ textAlign: 'center' }}>Số sản phẩm</th>
                <th style={{ textAlign: 'right' }}>Tồn kho</th>
                <th style={{ textAlign: 'right' }}>Đã bán</th>
                <th style={{ textAlign: 'right' }}>Doanh thu & Tỷ trọng</th>
                <th style={{ textAlign: 'right' }}>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {filteredBrands.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '36px', color: 'var(--slate)' }}>
                    Không tìm thấy nhãn hàng nào phù hợp
                  </td>
                </tr>
              ) : (
                filteredBrands.map((b, index) => {
                  const isTop1 = index === 0 && Number(b.totalRevenue || 0) > 0;
                  const isTop2 = index === 1 && Number(b.totalRevenue || 0) > 0;
                  const isTop3 = index === 2 && Number(b.totalRevenue || 0) > 0;

                  return (
                    <tr key={b.id}>
                      <td>
                        <span
                          style={{
                            display: 'inline-flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            width: '26px',
                            height: '26px',
                            borderRadius: '7px',
                            fontWeight: 800,
                            fontSize: '12px',
                            background: isTop1
                              ? '#fef3c7'
                              : isTop2
                              ? '#f1f5f9'
                              : isTop3
                              ? '#fff7ed'
                              : '#f8fafc',
                            color: isTop1
                              ? '#b45309'
                              : isTop2
                              ? '#475569'
                              : isTop3
                              ? '#c2410c'
                              : 'var(--navy)',
                          }}
                        >
                          #{index + 1}
                        </span>
                      </td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                          <img
                            src={b.logoUrl || '/brands/default.jpg'}
                            alt={b.name}
                            className="thumb-sm"
                            style={{ objectFit: 'contain', background: '#ffffff', padding: '2px' }}
                            onError={(e) => {
                              e.target.style.display = 'none';
                            }}
                          />
                          <div>
                            <div
                              style={{
                                fontWeight: 700,
                                fontSize: '13.5px',
                                color: 'var(--navy)',
                                cursor: 'pointer',
                              }}
                              onClick={() => handleOpenAnalytics(b.id)}
                              title="Bấm để xem phân tích chi tiết nhãn hàng"
                            >
                              {b.name}
                            </div>
                            <div style={{ fontSize: '11.5px', color: 'var(--slate)' }}>{b.slug}</div>
                          </div>
                        </div>
                      </td>
                      <td>
                        <span style={{ fontSize: '13px', color: 'var(--navy)', fontWeight: 500 }}>
                          {b.country || 'Việt Nam'}
                        </span>
                      </td>
                      <td style={{ textAlign: 'center' }}>
                        <span style={{ fontWeight: 700 }}>{b.totalProducts}</span>{' '}
                        <span style={{ fontSize: '11px', color: 'var(--slate)' }}>
                          ({b.activeProducts} bán / {b.inactiveProducts} ẩn)
                        </span>
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        <span style={{ fontWeight: 700, color: b.totalStock < 50 ? '#dc2626' : 'var(--navy)' }}>
                          {b.totalStock}
                        </span>
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        <span className="status-pill" style={{ background: '#f0fdf4', color: '#16a34a' }}>
                          {b.totalSold} sp
                        </span>
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        <div style={{ fontWeight: 800, color: 'var(--emerald)' }}>
                          {formatCurrency(b.totalRevenue)}
                        </div>
                        <div
                          style={{
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'flex-end',
                            gap: '6px',
                            marginTop: '2px',
                          }}
                        >
                          <div
                            style={{
                              width: '40px',
                              height: '4px',
                              background: '#e2e8f0',
                              borderRadius: '999px',
                              overflow: 'hidden',
                            }}
                          >
                            <div
                              style={{
                                width: `${Math.min(100, b.revenueSharePercent)}%`,
                                height: '100%',
                                background: 'var(--emerald)',
                              }}
                            />
                          </div>
                          <span style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>
                            {b.revenueSharePercent}%
                          </span>
                        </div>
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        <div style={{ display: 'inline-flex', gap: '6px' }}>
                          <button
                            type="button"
                            className="icon-action-btn"
                            onClick={() => handleOpenAnalytics(b.id)}
                            title="Xem báo cáo chi tiết nhãn hàng"
                          >
                            <BarChart2 size={15} />
                          </button>
                          <button
                            type="button"
                            className="icon-action-btn"
                            onClick={() => {
                              setError('');
                              setForm(b);
                              setModalOpen(true);
                            }}
                            title="Chỉnh sửa nhãn hàng"
                          >
                            <Pencil size={15} />
                          </button>
                          <button
                            type="button"
                            className="icon-action-btn danger"
                            onClick={() => handleDelete(b)}
                            title="Xóa nhãn hàng"
                          >
                            <Trash2 size={15} />
                          </button>
                        </div>
                      </td>
                    </tr>
                  );
                })
              )}
            </tbody>
          </table>
        )}
      </div>

      {/* ================= MODAL PHÂN TÍCH CHI TIẾT NHÃN HÀNG ================= */}
      {selectedBrandAnalytics && (
        <div className="modal-backdrop">
          <div className="modal-card" style={{ maxWidth: '820px' }}>
            <div className="modal-header">
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <img
                  src={selectedBrandAnalytics.logoUrl || '/brands/default.jpg'}
                  alt=""
                  style={{ width: '38px', height: '38px', objectFit: 'contain', borderRadius: '8px' }}
                />
                <div>
                  <h3 style={{ margin: 0 }}>Báo cáo hiệu suất: {selectedBrandAnalytics.name}</h3>
                  <span style={{ fontSize: '12px', color: 'var(--slate)' }}>
                    Xuất xứ: {selectedBrandAnalytics.country} | Slug: {selectedBrandAnalytics.slug}
                  </span>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setSelectedBrandAnalytics(null)}
                style={{ border: 'none', background: 'transparent', cursor: 'pointer' }}
              >
                <X size={20} />
              </button>
            </div>

            {/* Quick Metrics of Brand */}
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(4, 1fr)',
                gap: '12px',
                marginBottom: '18px',
              }}
            >
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Doanh thu hãng</div>
                <div style={{ fontSize: '16px', fontWeight: 800, color: 'var(--emerald)' }}>
                  {formatCurrency(selectedBrandAnalytics.totalRevenue)}
                </div>
              </div>
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Đóng góp sàn</div>
                <div style={{ fontSize: '16px', fontWeight: 800, color: '#2563eb' }}>
                  {selectedBrandAnalytics.revenueSharePercent}%
                </div>
              </div>
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Đã tiêu thụ</div>
                <div style={{ fontSize: '16px', fontWeight: 800, color: '#16a34a' }}>
                  {selectedBrandAnalytics.totalSold} sp
                </div>
              </div>
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Tồn kho hãng</div>
                <div style={{ fontSize: '16px', fontWeight: 800, color: '#d97706' }}>
                  {selectedBrandAnalytics.totalStock} sp
                </div>
              </div>
            </div>

            <h4 style={{ margin: '0 0 10px', fontSize: '14px', fontWeight: 700 }}>
              Danh sách sản phẩm thuộc nhãn hàng ({selectedBrandAnalytics.products.length})
            </h4>

            <div style={{ maxHeight: '380px', overflowY: 'auto' }}>
              <table className="data-table">
                <thead>
                  <tr>
                    <th>Sản phẩm</th>
                    <th>Danh mục</th>
                    <th style={{ textAlign: 'right' }}>Đã bán</th>
                    <th style={{ textAlign: 'right' }}>Doanh thu</th>
                    <th style={{ textAlign: 'right' }}>Đóng góp</th>
                    <th style={{ textAlign: 'right' }}>Tồn kho</th>
                  </tr>
                </thead>
                <tbody>
                  {selectedBrandAnalytics.products.map((p) => (
                    <tr key={p.productId}>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          <img src={p.thumbnailUrl} alt="" className="thumb-sm" style={{ width: '36px', height: '36px' }} />
                          <div>
                            <div style={{ fontWeight: 700, fontSize: '13px' }}>{p.name}</div>
                            <div style={{ fontSize: '11px', color: 'var(--slate)' }}>{p.variantCount} biến thể</div>
                          </div>
                        </div>
                      </td>
                      <td style={{ fontSize: '12.5px' }}>{p.categoryName}</td>
                      <td style={{ textAlign: 'right', fontWeight: 700 }}>{p.totalSold}</td>
                      <td style={{ textAlign: 'right', fontWeight: 700, color: 'var(--emerald)' }}>
                        {formatCurrency(p.totalRevenue)}
                      </td>
                      <td style={{ textAlign: 'right', fontWeight: 600, fontSize: '12px' }}>
                        {p.revenueSharePercent}%
                      </td>
                      <td style={{ textAlign: 'right', fontWeight: 600 }}>{p.totalStock}</td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <div className="modal-footer" style={{ marginTop: '16px' }}>
              <button
                type="button"
                className="btn-primary"
                onClick={() => setSelectedBrandAnalytics(null)}
              >
                Đóng
              </button>
            </div>
          </div>
        </div>
      )}

      {/* ================= MODAL THÊM / SỬA NHÃN HÀNG ================= */}
      {modalOpen && (
        <div className="modal-backdrop">
          <div className="modal-card" style={{ maxWidth: '480px' }}>
            <div className="modal-header">
              <h3>{form.id ? 'Cập nhật nhãn hàng' : 'Thêm nhãn hàng mới'}</h3>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                style={{ border: 'none', background: 'transparent', cursor: 'pointer' }}
              >
                <X size={20} />
              </button>
            </div>
            {error && <div className="error-banner">{error}</div>}
            <form onSubmit={handleSave} style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
              <div className="form-group">
                <label>Tên nhãn hàng</label>
                <input
                  value={form.name}
                  onChange={(e) => setForm({ ...form, name: e.target.value })}
                  placeholder="VD: Cacaovita Healthy"
                  required
                />
              </div>
              <div className="form-group">
                <label>Slug URL</label>
                <input
                  value={form.slug}
                  onChange={(e) => setForm({ ...form, slug: e.target.value })}
                  placeholder="VD: cacaovita-healthy"
                  required
                />
              </div>
              <div className="form-group">
                <label>Logo URL (Cloudinary hoặc đường dẫn ảnh)</label>
                <div style={{ display: 'flex', gap: '8px' }}>
                  <input
                    style={{ flex: 1 }}
                    value={form.logoUrl || ''}
                    onChange={(e) => setForm({ ...form, logoUrl: e.target.value })}
                    placeholder="https://..."
                  />
                  <label className="btn-secondary" style={{ cursor: 'pointer' }}>
                    <Upload size={15} />
                    <span>{uploading ? 'Đang tải...' : 'Upload'}</span>
                    <input type="file" accept="image/*" hidden onChange={handleLogoUpload} />
                  </label>
                </div>
              </div>
              <div className="form-group">
                <label>Quốc gia xuất xứ</label>
                <input
                  value={form.country || ''}
                  onChange={(e) => setForm({ ...form, country: e.target.value })}
                  placeholder="VD: Việt Nam, Bỉ, Pháp..."
                />
              </div>
              <div className="modal-footer">
                <button type="button" className="btn-secondary" onClick={() => setModalOpen(false)}>
                  Hủy
                </button>
                <button type="submit" className="btn-primary" disabled={saving || uploading}>
                  {saving ? 'Đang lưu...' : 'Lưu nhãn hàng'}
                </button>
              </div>
            </form>
          </div>
        </div>
      )}
    </AdminLayout>
  );
}

export default BrandsManagePage;
