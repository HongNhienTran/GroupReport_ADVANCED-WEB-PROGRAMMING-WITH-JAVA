import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  AlertTriangle,
  ArrowRight,
  ArrowUpDown,
  BarChart2,
  Building2,
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  CircleDollarSign,
  Download,
  ExternalLink,
  Filter,
  Globe,
  Package,
  Pencil,
  Plus,
  RefreshCw,
  RotateCcw,
  Search,
  ShoppingCart,
  Trash2,
  Upload,
  X,
} from 'lucide-react';
import { adminApi } from '../api/adminApi';
import AdminLayout from '../layouts/AdminLayout';

const EMPTY_BRAND = { id: null, name: '', slug: '', logoUrl: '', country: 'Việt Nam' };

const POPULAR_COUNTRIES = [
  'Việt Nam',
  'Bỉ',
  'Thụy Sĩ',
  'Pháp',
  'Đức',
  'Ý',
  'Nhật Bản',
  'Hàn Quốc',
  'Mỹ',
  'Úc',
];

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

function slugify(text) {
  if (!text) return '';
  return text
    .toString()
    .toLowerCase()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .replace(/[đĐ]/g, 'd')
    .replace(/[^a-z0-9 -]/g, '')
    .trim()
    .replace(/\s+/g, '-')
    .replace(/-+/g, '-');
}

function BrandsManagePage() {
  const navigate = useNavigate();

  const [brands, setBrands] = useState([]);
  const [loading, setLoading] = useState(true);

  // Bộ lọc thời gian & từ khóa
  const [range, setRange] = useState('30');
  const [keyword, setKeyword] = useState('');
  const [countryFilter, setCountryFilter] = useState('');
  const [statusFilter, setStatusFilter] = useState('all'); // 'all' | 'active_sales' | 'zero_sales' | 'low_stock' | 'out_of_stock' | 'has_products' | 'no_products'
  const [sortBy, setSortBy] = useState('revenue'); // 'revenue' | 'sold' | 'products' | 'stock'
  const [sortDir, setSortDir] = useState('desc'); // 'asc' | 'desc'

  // Phân trang
  const [currentPage, setCurrentPage] = useState(1);
  const [pageSize, setPageSize] = useState(10); // 10, 20, 50, -1 (all)

  // Modal Thêm/Sửa Brand
  const [modalOpen, setModalOpen] = useState(false);
  const [form, setForm] = useState(EMPTY_BRAND);
  const [autoSlug, setAutoSlug] = useState(true);
  const [uploading, setUploading] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');
  const [pageError, setPageError] = useState('');

  // Modal Phân tích chi tiết nhãn hàng (Brand Analytics Detail)
  const [selectedBrandAnalytics, setSelectedBrandAnalytics] = useState(null);
  const [analyticsLoading, setAnalyticsLoading] = useState(false);
  const [modalSearch, setModalSearch] = useState('');
  const [modalSortBy, setModalSortBy] = useState('revenue'); // 'revenue' | 'sold' | 'stock'

  // Tải dữ liệu hiệu suất nhãn hàng từ backend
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

  // Reset trang về 1 khi thay đổi điều kiện lọc
  useEffect(() => {
    setCurrentPage(1);
  }, [keyword, countryFilter, statusFilter, sortBy, sortDir, pageSize]);

  // Trích xuất danh sách quốc gia độc nhất từ dữ liệu thực tế
  const countryOptions = useMemo(() => {
    const set = new Set();
    brands.forEach((b) => {
      if (b.country && b.country.trim()) {
        set.add(b.country.trim());
      }
    });
    return Array.from(set).sort();
  }, [brands]);

  // Xử lý upload ảnh logo nhãn hàng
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

  // Thay đổi tên nhãn hàng và tự động cập nhật slug nếu autoSlug đang bật
  const handleNameChange = (val) => {
    setForm((prev) => ({
      ...prev,
      name: val,
      slug: autoSlug ? slugify(val) : prev.slug,
    }));
  };

  const handleSave = async (e) => {
    e.preventDefault();
    setSaving(true);
    setError('');
    try {
      const payload = {
        name: form.name.trim(),
        slug: form.slug.trim(),
        logoUrl: form.logoUrl?.trim() || '',
        country: form.country?.trim() || 'Việt Nam',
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
    setPageError('');
    if (brand.totalProducts > 0) {
      setPageError(`Không thể xóa nhãn hàng "${brand.name}" vì đang có ${brand.totalProducts} sản phẩm liên kết.`);
      return;
    }
    if (!window.confirm(`Xác nhận xóa nhãn hàng "${brand.name}" khỏi hệ thống?`)) return;
    try {
      await adminApi.deleteBrand(brand.id);
      loadBrandPerformance(range);
    } catch (err) {
      setPageError(err.response?.data?.message || 'Không thể xóa nhãn hàng');
    }
  };

  // Mở modal phân tích chi tiết sản phẩm thuộc nhãn hàng
  const handleOpenAnalytics = async (brandId) => {
    setPageError('');
    setAnalyticsLoading(true);
    setModalSearch('');
    setModalSortBy('revenue');
    try {
      const params = {};
      if (range !== 'all') {
        params.fromDate = toIsoLocalDateTime(Number(range));
      }
      const res = await adminApi.getBrandDetailAnalytics(brandId, params);
      setSelectedBrandAnalytics(res.data);
    } catch (err) {
      setPageError(err.response?.data?.message || 'Không thể tải phân tích chi tiết nhãn hàng');
    } finally {
      setAnalyticsLoading(false);
    }
  };

  // Toggle hướng sắp xếp
  const handleSortToggle = (field) => {
    if (sortBy === field) {
      setSortDir((prev) => (prev === 'asc' ? 'desc' : 'asc'));
    } else {
      setSortBy(field);
      setSortDir('desc');
    }
  };

  // Reset tất cả bộ lọc về mặc định
  const handleResetFilters = () => {
    setKeyword('');
    setCountryFilter('');
    setStatusFilter('all');
    setSortBy('revenue');
    setSortDir('desc');
    setCurrentPage(1);
  };

  // Lọc và sắp xếp client-side
  const filteredBrands = useMemo(() => {
    return brands
      .filter((b) => {
        // Lọc từ khóa
        const kw = keyword.trim().toLowerCase();
        const matchKw =
          !kw ||
          b.name.toLowerCase().includes(kw) ||
          b.slug.toLowerCase().includes(kw) ||
          (b.country && b.country.toLowerCase().includes(kw));

        // Lọc quốc gia
        const matchCountry = !countryFilter || b.country === countryFilter;

        // Lọc tình trạng kinh doanh & tồn kho
        let matchStatus = true;
        if (statusFilter === 'active_sales') {
          matchStatus = Number(b.totalRevenue || 0) > 0;
        } else if (statusFilter === 'zero_sales') {
          matchStatus = Number(b.totalRevenue || 0) === 0;
        } else if (statusFilter === 'low_stock') {
          matchStatus = Number(b.totalStock || 0) > 0 && Number(b.totalStock || 0) < 50;
        } else if (statusFilter === 'out_of_stock') {
          matchStatus = Number(b.totalStock || 0) === 0;
        } else if (statusFilter === 'has_products') {
          matchStatus = Number(b.totalProducts || 0) > 0;
        } else if (statusFilter === 'no_products') {
          matchStatus = Number(b.totalProducts || 0) === 0;
        }

        return matchKw && matchCountry && matchStatus;
      })
      .sort((a, b) => {
        let diff = 0;
        if (sortBy === 'sold') {
          diff = Number(b.totalSold || 0) - Number(a.totalSold || 0);
        } else if (sortBy === 'products') {
          diff = Number(b.totalProducts || 0) - Number(a.totalProducts || 0);
        } else if (sortBy === 'stock') {
          diff = Number(b.totalStock || 0) - Number(a.totalStock || 0);
        } else if (sortBy === 'name') {
          diff = a.name.localeCompare(b.name, 'vi');
          return sortDir === 'asc' ? diff : -diff;
        } else {
          // revenue
          diff = Number(b.totalRevenue || 0) - Number(a.totalRevenue || 0);
        }
        return sortDir === 'asc' ? -diff : diff;
      });
  }, [brands, keyword, countryFilter, statusFilter, sortBy, sortDir]);

  // Phân trang cho bảng nhãn hàng
  const totalItems = filteredBrands.length;
  const isPaged = pageSize > 0;
  const totalPages = isPaged ? Math.max(1, Math.ceil(totalItems / pageSize)) : 1;
  const safePage = Math.min(currentPage, totalPages);

  const displayedBrands = useMemo(() => {
    if (!isPaged) return filteredBrands;
    const startIndex = (safePage - 1) * pageSize;
    return filteredBrands.slice(startIndex, startIndex + pageSize);
  }, [filteredBrands, isPaged, safePage, pageSize]);

  // Xuất file CSV báo cáo nhãn hàng
  const handleExportCsv = () => {
    setPageError('');
    if (filteredBrands.length === 0) {
      setPageError('Không có dữ liệu để xuất file CSV');
      return;
    }
    const headers = [
      'STT',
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

  // Xuất file CSV cho các sản phẩm của riêng nhãn hàng trong modal
  const handleExportBrandProductsCsv = () => {
    setPageError('');
    if (!selectedBrandAnalytics || !selectedBrandAnalytics.products?.length) {
      setPageError('Không có dữ liệu sản phẩm để xuất');
      return;
    }
    const headers = [
      'STT',
      'Ma San Pham',
      'Ten San Pham',
      'So Bien The',
      'Danh Muc',
      'So Luong Da Ban',
      'Doanh Thu (VND)',
      'Ty Le Dong Gop Hang (%)',
      'Ton Kho',
    ];
    const rows = selectedBrandAnalytics.products.map((p, idx) => [
      idx + 1,
      p.productId,
      `"${p.name.replace(/"/g, '""')}"`,
      p.variantCount,
      `"${p.categoryName || ''}"`,
      p.totalSold,
      Math.round(p.totalRevenue || 0),
      p.revenueSharePercent,
      p.totalStock,
    ]);
    const csvContent = '\uFEFF' + [headers.join(','), ...rows.map((r) => r.join(','))].join('\r\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.setAttribute('href', url);
    link.setAttribute('download', `San_pham_${selectedBrandAnalytics.slug}_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  // Danh sách sản phẩm trong modal có hỗ trợ tìm kiếm và sắp xếp nội bộ
  const modalFilteredProducts = useMemo(() => {
    if (!selectedBrandAnalytics || !selectedBrandAnalytics.products) return [];
    return selectedBrandAnalytics.products
      .filter((p) => {
        const kw = modalSearch.trim().toLowerCase();
        return !kw || p.name.toLowerCase().includes(kw) || (p.categoryName && p.categoryName.toLowerCase().includes(kw));
      })
      .sort((a, b) => {
        if (modalSortBy === 'sold') return (b.totalSold || 0) - (a.totalSold || 0);
        if (modalSortBy === 'stock') return (b.totalStock || 0) - (a.totalStock || 0);
        return (b.totalRevenue || 0) - (a.totalRevenue || 0);
      });
  }, [selectedBrandAnalytics, modalSearch, modalSortBy]);

  // Tổng hợp số liệu KPI toàn sàn
  const totalFloorRev = brands.reduce((sum, b) => sum + Number(b.totalRevenue || 0), 0);
  const totalFloorSold = brands.reduce((sum, b) => sum + Number(b.totalSold || 0), 0);
  const totalFloorStock = brands.reduce((sum, b) => sum + Number(b.totalStock || 0), 0);
  const lowStockBrandCount = brands.filter((b) => Number(b.totalStock || 0) < 50).length;

  return (
    <AdminLayout title="Quản lý & Hiệu quả Nhãn hàng">
      {pageError && (
        <div className="error-banner" style={{ marginBottom: '14px' }}>
          {pageError}
        </div>
      )}
      {/* 4 Thẻ KPI Tương tác - Bấm để kích hoạt lọc & sắp xếp nhanh */}
      <div
        className="stats-grid"
        style={{
          gridTemplateColumns: 'repeat(auto-fit, minmax(210px, 1fr))',
          marginBottom: '22px',
        }}
      >
        <div
          className="stat-card"
          onClick={handleResetFilters}
          style={{ cursor: 'pointer', transition: 'transform 0.15s, box-shadow 0.15s' }}
          title="Bấm để xem tất cả nhãn hàng"
        >
          <div>
            <div className="stat-label">Tổng nhãn hàng đối tác</div>
            <div className="stat-value" style={{ fontSize: '24px' }}>
              {brands.length}
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              {brands.filter((b) => b.totalProducts > 0).length} hãng đang có sản phẩm
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#eff6ff', color: '#2563eb' }}>
            <Building2 size={22} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => {
            setSortBy('revenue');
            setSortDir('desc');
          }}
          style={{ cursor: 'pointer', transition: 'transform 0.15s, box-shadow 0.15s' }}
          title="Bấm để sắp xếp theo Doanh thu cao nhất"
        >
          <div>
            <div className="stat-label">Doanh thu đối tác mang lại</div>
            <div className="stat-value" style={{ fontSize: '24px', color: 'var(--emerald)' }}>
              {formatCurrency(totalFloorRev)}
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Xếp hạng theo dòng tiền
            </div>
          </div>
          <div className="stat-icon">
            <CircleDollarSign size={22} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => {
            setSortBy('sold');
            setSortDir('desc');
          }}
          style={{ cursor: 'pointer', transition: 'transform 0.15s, box-shadow 0.15s' }}
          title="Bấm để sắp xếp theo Lượng tiêu thụ nhiều nhất"
        >
          <div>
            <div className="stat-label">Tổng sản phẩm đã tiêu thụ</div>
            <div className="stat-value" style={{ fontSize: '24px', color: '#0284c7' }}>
              {totalFloorSold} <span style={{ fontSize: '13px', fontWeight: 600 }}>sp</span>
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Từ các đơn hàng thành công
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#f0f9ff', color: '#0284c7' }}>
            <ShoppingCart size={22} />
          </div>
        </div>

        <div
          className="stat-card"
          onClick={() => {
            setStatusFilter(statusFilter === 'low_stock' ? 'all' : 'low_stock');
          }}
          style={{
            cursor: 'pointer',
            border: statusFilter === 'low_stock' ? '2px solid #d97706' : undefined,
            transition: 'transform 0.15s, box-shadow 0.15s',
          }}
          title="Bấm để lọc các nhãn hàng có nguy cơ thiếu hàng (<50 sp)"
        >
          <div>
            <div className="stat-label">Tổng tồn kho toàn sàn</div>
            <div className="stat-value" style={{ fontSize: '24px', color: '#d97706' }}>
              {totalFloorStock} <span style={{ fontSize: '13px', fontWeight: 600 }}>sp</span>
            </div>
            <div style={{ marginTop: '4px', fontSize: '11.5px', color: lowStockBrandCount > 0 ? '#dc2626' : 'var(--slate)', fontWeight: 600 }}>
              {lowStockBrandCount > 0 ? `⚠️ ${lowStockBrandCount} hãng tồn thấp (<50)` : 'Tồn kho dồi dào'}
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
            <h2>Hiệu suất & Xếp hạng Nhãn hàng ({totalItems})</h2>
            <p style={{ margin: '3px 0 0', fontSize: '12.5px', color: 'var(--slate)' }}>
              Giám sát sức khỏe thương hiệu, cơ cấu doanh thu và mức độ đóng góp toàn hệ thống.
            </p>
          </div>

          <div className="toolbar-group">
            <button
              type="button"
              className="btn-secondary"
              onClick={handleExportCsv}
              title="Xuất bảng xếp hạng ra file Excel CSV chuẩn UTF-8"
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
                setAutoSlug(true);
                setModalOpen(true);
              }}
            >
              <Plus size={16} />
              <span>Thêm nhãn hàng</span>
            </button>
          </div>
        </div>

        {/* Thanh công cụ lọc thông minh đa chiều */}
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
            {/* Ô tìm kiếm từ khóa */}
            <div style={{ position: 'relative' }}>
              <input
                type="text"
                className="search-input"
                style={{ width: '230px', paddingLeft: '32px' }}
                placeholder="Tìm tên, slug, quốc gia..."
                value={keyword}
                onChange={(e) => setKeyword(e.target.value)}
              />
              <Search
                size={14}
                style={{ position: 'absolute', left: '10px', top: '50%', transform: 'translateY(-50%)', color: 'var(--slate)' }}
              />
              {keyword && (
                <button
                  type="button"
                  onClick={() => setKeyword('')}
                  style={{
                    position: 'absolute',
                    right: '8px',
                    top: '50%',
                    transform: 'translateY(-50%)',
                    border: 'none',
                    background: 'transparent',
                    cursor: 'pointer',
                    color: 'var(--slate)',
                  }}
                >
                  <X size={14} />
                </button>
              )}
            </div>

            {/* Lọc khoảng thời gian */}
            <select
              className="select-input"
              value={range}
              onChange={(e) => setRange(e.target.value)}
              title="Khoảng thời gian thống kê"
            >
              <option value="7">7 ngày qua</option>
              <option value="30">30 ngày qua</option>
              <option value="90">90 ngày qua</option>
              <option value="all">Toàn bộ thời gian</option>
            </select>

            {/* Lọc theo quốc gia (Tự động trích xuất các quốc gia có thật) */}
            <select
              className="select-input"
              value={countryFilter}
              onChange={(e) => setCountryFilter(e.target.value)}
            >
              <option value="">Tất cả quốc gia ({countryOptions.length})</option>
              {countryOptions.map((country) => (
                <option key={country} value={country}>
                  {country}
                </option>
              ))}
            </select>

            {/* Lọc tình trạng kinh doanh & tồn kho */}
            <select
              className="select-input"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
            >
              <option value="all">Tất cả tình trạng</option>
              <option value="active_sales">Đang phát sinh doanh số</option>
              <option value="zero_sales">Chưa có doanh số</option>
              <option value="low_stock">⚠️ Cảnh báo tồn kho thấp (&lt; 50 sp)</option>
              <option value="out_of_stock">❌ Đã hết hàng (0 sp)</option>
              <option value="has_products">Đã có sản phẩm</option>
              <option value="no_products">Chưa liên kết sản phẩm</option>
            </select>

            {/* Nút reset bộ lọc nếu có điều kiện đang lọc */}
            {(keyword || countryFilter || statusFilter !== 'all') && (
              <button
                type="button"
                className="btn-secondary"
                style={{ padding: '6px 10px', fontSize: '12px' }}
                onClick={handleResetFilters}
                title="Khôi phục bộ lọc mặc định"
              >
                <RotateCcw size={13} />
                <span>Đặt lại</span>
              </button>
            )}
          </div>

          {/* Sắp xếp nhanh và hướng sắp xếp */}
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <span style={{ fontSize: '12px', color: 'var(--slate)', fontWeight: 600 }}>Sắp xếp:</span>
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
                { key: 'products', label: 'Số sp' },
                { key: 'stock', label: 'Tồn kho' },
                { key: 'name', label: 'Tên A-Z' },
              ].map(({ key, label }) => {
                const isActive = sortBy === key;
                return (
                  <button
                    key={key}
                    type="button"
                    style={{
                      border: 'none',
                      outline: 'none',
                      padding: '5px 9px',
                      borderRadius: '6px',
                      fontSize: '12px',
                      fontWeight: 700,
                      cursor: 'pointer',
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '4px',
                      background: isActive ? 'var(--mint-bg)' : 'transparent',
                      color: isActive ? 'var(--emerald)' : 'var(--slate)',
                    }}
                    onClick={() => handleSortToggle(key)}
                  >
                    <span>{label}</span>
                    {isActive && (
                      <span style={{ fontSize: '10px' }}>
                        {sortDir === 'asc' ? '▲' : '▼'}
                      </span>
                    )}
                  </button>
                );
              })}
            </div>
          </div>
        </div>

        {/* Bảng dữ liệu nhãn hàng */}
        {loading ? (
          <div style={{ padding: '40px', textAlign: 'center', color: 'var(--slate)' }}>
            <RefreshCw size={24} className="spin" style={{ marginBottom: '8px', display: 'inline-block' }} />
            <div>Đang tải và tổng hợp dữ liệu hiệu suất nhãn hàng...</div>
          </div>
        ) : (
          <table className="data-table">
            <thead>
              <tr>
                <th style={{ width: '56px' }}>Hạng</th>
                <th>Nhãn hàng</th>
                <th>Quốc gia</th>
                <th style={{ textAlign: 'center' }}>Sản phẩm</th>
                <th style={{ textAlign: 'right' }}>Tồn kho</th>
                <th style={{ textAlign: 'right' }}>Đã tiêu thụ</th>
                <th style={{ textAlign: 'right' }}>Doanh thu & Đóng góp</th>
                <th style={{ textAlign: 'right', width: '130px' }}>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {displayedBrands.length === 0 ? (
                <tr>
                  <td colSpan={8} style={{ textAlign: 'center', padding: '42px 20px', color: 'var(--slate)' }}>
                    <div style={{ marginBottom: '8px', fontSize: '15px', fontWeight: 600 }}>
                      Không tìm thấy nhãn hàng nào phù hợp với điều kiện lọc
                    </div>
                    <button
                      type="button"
                      className="btn-secondary"
                      style={{ fontSize: '12px', padding: '6px 12px' }}
                      onClick={handleResetFilters}
                    >
                      Xóa bộ lọc để xem tất cả
                    </button>
                  </td>
                </tr>
              ) : (
                displayedBrands.map((b, index) => {
                  const globalIndex = isPaged ? (safePage - 1) * pageSize + index : index;
                  const isTop1 = globalIndex === 0 && Number(b.totalRevenue || 0) > 0;
                  const isTop2 = globalIndex === 1 && Number(b.totalRevenue || 0) > 0;
                  const isTop3 = globalIndex === 2 && Number(b.totalRevenue || 0) > 0;

                  const isLowStock = Number(b.totalStock || 0) > 0 && Number(b.totalStock || 0) < 50;
                  const isOutOfStock = Number(b.totalStock || 0) === 0;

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
                          #{globalIndex + 1}
                        </span>
                      </td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                          <img
                            src={b.logoUrl || '/brands/default.jpg'}
                            alt={b.name}
                            className="thumb-sm"
                            style={{
                              width: '42px',
                              height: '42px',
                              objectFit: 'contain',
                              background: '#ffffff',
                              border: '1px solid var(--border)',
                              borderRadius: '8px',
                              padding: '2px',
                            }}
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
                            <div style={{ fontSize: '11.5px', color: 'var(--slate)' }}>
                              slug: <span style={{ fontFamily: 'monospace' }}>{b.slug}</span>
                            </div>
                          </div>
                        </div>
                      </td>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '5px' }}>
                          <Globe size={13} style={{ color: 'var(--slate)' }} />
                          <span style={{ fontSize: '13px', color: 'var(--navy)', fontWeight: 500 }}>
                            {b.country || 'Việt Nam'}
                          </span>
                        </div>
                      </td>
                      <td style={{ textAlign: 'center' }}>
                        <div style={{ fontWeight: 700, fontSize: '13.5px' }}>{b.totalProducts}</div>
                        <div style={{ fontSize: '11px', color: 'var(--slate)', marginTop: '2px' }}>
                          <span style={{ color: '#16a34a', fontWeight: 600 }}>{b.activeProducts} bán</span> /{' '}
                          <span style={{ color: '#94a3b8' }}>{b.inactiveProducts} ẩn</span>
                        </div>
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        {isOutOfStock ? (
                          <span
                            className="status-pill"
                            style={{ background: '#fee2e2', color: '#b91c1c', fontSize: '11.5px' }}
                            title="Hết hàng toàn bộ sản phẩm của hãng"
                          >
                            <AlertTriangle size={12} style={{ marginRight: '4px' }} />
                            0 (Hết)
                          </span>
                        ) : isLowStock ? (
                          <div>
                            <div style={{ fontWeight: 700, color: '#d97706', fontSize: '13.5px' }}>
                              {b.totalStock} sp
                            </div>
                            <span style={{ fontSize: '10.5px', color: '#b45309', fontWeight: 600 }}>
                              ⚠️ Tồn kho thấp
                            </span>
                          </div>
                        ) : (
                          <span style={{ fontWeight: 700, fontSize: '13.5px', color: 'var(--navy)' }}>
                            {b.totalStock} sp
                          </span>
                        )}
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        <span className="status-pill" style={{ background: '#f0fdf4', color: '#16a34a', fontWeight: 700 }}>
                          {b.totalSold} sp
                        </span>
                      </td>
                      <td style={{ textAlign: 'right' }}>
                        <div style={{ fontWeight: 800, color: 'var(--emerald)', fontSize: '14px' }}>
                          {formatCurrency(b.totalRevenue)}
                        </div>
                        <div
                          style={{
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'flex-end',
                            gap: '6px',
                            marginTop: '3px',
                          }}
                        >
                          <div
                            style={{
                              width: '45px',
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
                            title="Xem báo cáo chi tiết sản phẩm của hãng"
                          >
                            <BarChart2 size={15} />
                          </button>
                          <button
                            type="button"
                            className="icon-action-btn"
                            onClick={() => {
                              setError('');
                              setForm(b);
                              setAutoSlug(false);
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
                            title={
                              b.totalProducts > 0
                                ? `Không thể xóa vì đang có ${b.totalProducts} sản phẩm`
                                : 'Xóa nhãn hàng'
                            }
                            style={{
                              opacity: b.totalProducts > 0 ? 0.45 : 1,
                              cursor: b.totalProducts > 0 ? 'not-allowed' : 'pointer',
                            }}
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

        {/* Thanh phân trang và tóm tắt hiển thị */}
        <div
          style={{
            padding: '12px 20px',
            background: '#ffffff',
            borderTop: '1px solid var(--border)',
            display: 'flex',
            flexWrap: 'wrap',
            alignItems: 'center',
            justifyContent: 'space-between',
            gap: '12px',
          }}
        >
          <div style={{ fontSize: '12.5px', color: 'var(--slate)' }}>
            {totalItems > 0 ? (
              <>
                Hiển thị <strong>{(safePage - 1) * pageSize + 1}</strong> -{' '}
                <strong>{Math.min(safePage * pageSize, totalItems)}</strong> trong tổng số{' '}
                <strong>{totalItems}</strong> nhãn hàng
              </>
            ) : (
              '0 nhãn hàng'
            )}
          </div>

          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
            <div style={{ display: 'flex', alignItems: 'center', gap: '6px', fontSize: '12.5px' }}>
              <span style={{ color: 'var(--slate)' }}>Hiển thị:</span>
              <select
                className="select-input"
                style={{ padding: '4px 8px', fontSize: '12px' }}
                value={pageSize}
                onChange={(e) => setPageSize(Number(e.target.value))}
              >
                <option value={5}>5 / trang</option>
                <option value={10}>10 / trang</option>
                <option value={20}>20 / trang</option>
                <option value={-1}>Tất cả</option>
              </select>
            </div>

            {isPaged && totalPages > 1 && (
              <div style={{ display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
                <button
                  type="button"
                  className="btn-secondary"
                  style={{ padding: '5px 8px', minWidth: 'auto' }}
                  disabled={safePage <= 1}
                  onClick={() => setCurrentPage((p) => Math.max(1, p - 1))}
                  title="Trang trước"
                >
                  <ChevronLeft size={14} />
                </button>

                {Array.from({ length: totalPages }, (_, i) => i + 1).map((num) => (
                  <button
                    key={num}
                    type="button"
                    style={{
                      border: '1px solid var(--border)',
                      background: num === safePage ? 'var(--mint-bg)' : '#ffffff',
                      color: num === safePage ? 'var(--emerald)' : 'var(--navy)',
                      fontWeight: num === safePage ? 800 : 500,
                      borderRadius: '6px',
                      padding: '4px 9px',
                      fontSize: '12px',
                      cursor: 'pointer',
                    }}
                    onClick={() => setCurrentPage(num)}
                  >
                    {num}
                  </button>
                ))}

                <button
                  type="button"
                  className="btn-secondary"
                  style={{ padding: '5px 8px', minWidth: 'auto' }}
                  disabled={safePage >= totalPages}
                  onClick={() => setCurrentPage((p) => Math.min(totalPages, p + 1))}
                  title="Trang tiếp"
                >
                  <ChevronRight size={14} />
                </button>
              </div>
            )}
          </div>
        </div>
      </div>

      {/* ================= MODAL PHÂN TÍCH CHI TIẾT SẢN PHẨM NHÃN HÀNG ================= */}
      {selectedBrandAnalytics && (
        <div className="modal-backdrop">
          <div className="modal-card" style={{ maxWidth: '860px', width: '92%' }}>
            <div className="modal-header">
              <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                <img
                  src={selectedBrandAnalytics.logoUrl || '/brands/default.jpg'}
                  alt=""
                  style={{
                    width: '42px',
                    height: '42px',
                    objectFit: 'contain',
                    borderRadius: '8px',
                    border: '1px solid var(--border)',
                    padding: '2px',
                    background: '#ffffff',
                  }}
                  onError={(e) => {
                    e.target.style.display = 'none';
                  }}
                />
                <div>
                  <h3 style={{ margin: 0, fontSize: '17px' }}>
                    Báo cáo kinh doanh: {selectedBrandAnalytics.name}
                  </h3>
                  <span style={{ fontSize: '12px', color: 'var(--slate)' }}>
                    Xuất xứ: <strong>{selectedBrandAnalytics.country}</strong> | Slug:{' '}
                    <code>{selectedBrandAnalytics.slug}</code>
                  </span>
                </div>
              </div>
              <button
                type="button"
                onClick={() => setSelectedBrandAnalytics(null)}
                style={{ border: 'none', background: 'transparent', cursor: 'pointer', padding: '4px' }}
              >
                <X size={20} />
              </button>
            </div>

            {/* Quick Metrics Cards */}
            <div
              style={{
                display: 'grid',
                gridTemplateColumns: 'repeat(auto-fit, minmax(160px, 1fr))',
                gap: '12px',
                marginBottom: '18px',
              }}
            >
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px', border: '1px solid var(--border)' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Doanh thu mang lại</div>
                <div style={{ fontSize: '18px', fontWeight: 800, color: 'var(--emerald)' }}>
                  {formatCurrency(selectedBrandAnalytics.totalRevenue)}
                </div>
              </div>
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px', border: '1px solid var(--border)' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Tỷ trọng toàn sàn</div>
                <div style={{ fontSize: '18px', fontWeight: 800, color: '#2563eb' }}>
                  {selectedBrandAnalytics.revenueSharePercent}%
                </div>
              </div>
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px', border: '1px solid var(--border)' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Lượng đã tiêu thụ</div>
                <div style={{ fontSize: '18px', fontWeight: 800, color: '#16a34a' }}>
                  {selectedBrandAnalytics.totalSold} sp
                </div>
              </div>
              <div style={{ padding: '12px', background: '#f8fafc', borderRadius: '10px', border: '1px solid var(--border)' }}>
                <div style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>Tồn kho hiện tại</div>
                <div style={{ fontSize: '18px', fontWeight: 800, color: '#d97706' }}>
                  {selectedBrandAnalytics.totalStock} sp
                </div>
              </div>
            </div>

            {/* Toolbar bên trong modal sản phẩm */}
            <div
              style={{
                display: 'flex',
                flexWrap: 'wrap',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '10px',
                marginBottom: '12px',
              }}
            >
              <h4 style={{ margin: 0, fontSize: '14.5px', fontWeight: 700 }}>
                Danh mục sản phẩm ({modalFilteredProducts.length})
              </h4>

              <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                <div style={{ position: 'relative' }}>
                  <input
                    type="text"
                    className="search-input"
                    style={{ width: '180px', padding: '6px 10px 6px 28px', fontSize: '12px' }}
                    placeholder="Tìm sản phẩm..."
                    value={modalSearch}
                    onChange={(e) => setModalSearch(e.target.value)}
                  />
                  <Search
                    size={13}
                    style={{ position: 'absolute', left: '8px', top: '50%', transform: 'translateY(-50%)', color: 'var(--slate)' }}
                  />
                </div>

                <select
                  className="select-input"
                  style={{ padding: '6px 10px', fontSize: '12px' }}
                  value={modalSortBy}
                  onChange={(e) => setModalSortBy(e.target.value)}
                >
                  <option value="revenue">Xếp theo Doanh thu</option>
                  <option value="sold">Xếp theo Đã bán</option>
                  <option value="stock">Xếp theo Tồn kho</option>
                </select>

                <button
                  type="button"
                  className="btn-secondary"
                  style={{ padding: '6px 10px', fontSize: '12px' }}
                  onClick={handleExportBrandProductsCsv}
                  title="Xuất file CSV danh sách sản phẩm của hãng"
                >
                  <Download size={13} />
                  <span>Xuất CSV</span>
                </button>
              </div>
            </div>

            {/* Bảng sản phẩm thuộc nhãn hàng */}
            <div style={{ maxHeight: '360px', overflowY: 'auto', border: '1px solid var(--border)', borderRadius: '8px' }}>
              <table className="data-table" style={{ margin: 0 }}>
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
                  {modalFilteredProducts.length === 0 ? (
                    <tr>
                      <td colSpan={6} style={{ textAlign: 'center', padding: '24px', color: 'var(--slate)' }}>
                        Không có sản phẩm nào phù hợp
                      </td>
                    </tr>
                  ) : (
                    modalFilteredProducts.map((p) => {
                      const isLow = Number(p.totalStock || 0) < 10;
                      return (
                        <tr key={p.productId}>
                          <td>
                            <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                              <img
                                src={p.thumbnailUrl || '/placeholder.png'}
                                alt=""
                                className="thumb-sm"
                                style={{ width: '38px', height: '38px', borderRadius: '6px', objectFit: 'cover' }}
                              />
                              <div>
                                <div style={{ fontWeight: 700, fontSize: '13px', color: 'var(--navy)' }}>
                                  {p.name}
                                </div>
                                <div style={{ fontSize: '11px', color: 'var(--slate)' }}>
                                  {p.variantCount} biến thể quy cách
                                </div>
                              </div>
                            </div>
                          </td>
                          <td style={{ fontSize: '12.5px' }}>{p.categoryName || 'Chưa phân loại'}</td>
                          <td style={{ textAlign: 'right', fontWeight: 700 }}>
                            <span style={{ color: '#16a34a' }}>{p.totalSold}</span>
                          </td>
                          <td style={{ textAlign: 'right', fontWeight: 700, color: 'var(--emerald)' }}>
                            {formatCurrency(p.totalRevenue)}
                          </td>
                          <td style={{ textAlign: 'right', fontWeight: 600, fontSize: '12px' }}>
                            {p.revenueSharePercent}%
                          </td>
                          <td style={{ textAlign: 'right' }}>
                            {isLow ? (
                              <span style={{ color: '#dc2626', fontWeight: 700, fontSize: '12px' }} title="Tồn kho thấp (<10 sp)">
                                ⚠️ {p.totalStock}
                              </span>
                            ) : (
                              <span style={{ fontWeight: 600 }}>{p.totalStock}</span>
                            )}
                          </td>
                        </tr>
                      );
                    })
                  )}
                </tbody>
              </table>
            </div>

            {/* Modal Footer with Quick Link to Products Manage */}
            <div
              className="modal-footer"
              style={{
                marginTop: '16px',
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
              }}
            >
              <button
                type="button"
                className="btn-secondary"
                style={{ fontSize: '12.5px', display: 'inline-flex', alignItems: 'center', gap: '6px' }}
                onClick={() => {
                  setSelectedBrandAnalytics(null);
                  navigate(`/admin/products?tab=list&search=${encodeURIComponent(selectedBrandAnalytics.name)}`);
                }}
              >
                <span>Xem trong Quản lý sản phẩm</span>
                <ExternalLink size={13} />
              </button>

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
          <div className="modal-card" style={{ maxWidth: '500px' }}>
            <div className="modal-header">
              <h3>{form.id ? 'Cập nhật nhãn hàng' : 'Thêm nhãn hàng mới'}</h3>
              <button
                type="button"
                onClick={() => setModalOpen(false)}
                style={{ border: 'none', background: 'transparent', cursor: 'pointer', padding: '4px' }}
              >
                <X size={20} />
              </button>
            </div>

            {error && <div className="error-banner">{error}</div>}

            <form onSubmit={handleSave} style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
              {/* Tên nhãn hàng */}
              <div className="form-group">
                <label>
                  Tên nhãn hàng <span style={{ color: 'red' }}>*</span>
                </label>
                <input
                  value={form.name}
                  onChange={(e) => handleNameChange(e.target.value)}
                  placeholder="VD: Cacaovita Healthy"
                  required
                />
              </div>

              {/* Slug URL */}
              <div className="form-group">
                <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', marginBottom: '4px' }}>
                  <label style={{ margin: 0 }}>
                    Slug URL <span style={{ color: 'red' }}>*</span>
                  </label>
                  <label
                    style={{
                      fontSize: '11px',
                      color: 'var(--slate)',
                      display: 'inline-flex',
                      alignItems: 'center',
                      gap: '4px',
                      cursor: 'pointer',
                    }}
                  >
                    <input
                      type="checkbox"
                      checked={autoSlug}
                      onChange={(e) => {
                        setAutoSlug(e.target.checked);
                        if (e.target.checked) {
                          setForm((prev) => ({ ...prev, slug: slugify(prev.name) }));
                        }
                      }}
                    />
                    Tự động tạo từ tên
                  </label>
                </div>
                <input
                  value={form.slug}
                  onChange={(e) => {
                    setAutoSlug(false);
                    setForm({ ...form, slug: e.target.value });
                  }}
                  placeholder="VD: cacaovita-healthy"
                  required
                />
              </div>

              {/* Logo URL và Xem trước ảnh */}
              <div className="form-group">
                <label>Logo nhãn hàng</label>
                <div style={{ display: 'flex', gap: '10px', alignItems: 'flex-start' }}>
                  {/* Khung xem trước logo */}
                  <div
                    style={{
                      width: '54px',
                      height: '54px',
                      borderRadius: '8px',
                      border: '1px dashed var(--border)',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      background: '#f8fafc',
                      flexShrink: 0,
                      overflow: 'hidden',
                    }}
                  >
                    {form.logoUrl ? (
                      <img
                        src={form.logoUrl}
                        alt="Logo Preview"
                        style={{ width: '100%', height: '100%', objectFit: 'contain' }}
                        onError={(e) => {
                          e.target.style.display = 'none';
                        }}
                      />
                    ) : (
                      <Building2 size={22} style={{ color: 'var(--slate)' }} />
                    )}
                  </div>

                  <div style={{ flex: 1, display: 'flex', flexDirection: 'column', gap: '6px' }}>
                    <div style={{ display: 'flex', gap: '6px' }}>
                      <input
                        style={{ flex: 1 }}
                        value={form.logoUrl || ''}
                        onChange={(e) => setForm({ ...form, logoUrl: e.target.value })}
                        placeholder="https://... hoặc upload file"
                      />
                      <label className="btn-secondary" style={{ cursor: 'pointer', flexShrink: 0, padding: '7px 11px' }}>
                        <Upload size={14} />
                        <span>{uploading ? '...' : 'Upload'}</span>
                        <input type="file" accept="image/*" hidden onChange={handleLogoUpload} />
                      </label>
                    </div>
                    <span style={{ fontSize: '11px', color: 'var(--slate)' }}>
                      Nên dùng ảnh PNG nền trong suốt hoặc JPG hình vuông.
                    </span>
                  </div>
                </div>
              </div>

              {/* Quốc gia xuất xứ với Gợi ý datalist */}
              <div className="form-group">
                <label>Quốc gia xuất xứ</label>
                <input
                  list="country-suggestions"
                  value={form.country || ''}
                  onChange={(e) => setForm({ ...form, country: e.target.value })}
                  placeholder="VD: Việt Nam, Bỉ, Thụy Sĩ, Pháp..."
                />
                <datalist id="country-suggestions">
                  {POPULAR_COUNTRIES.map((c) => (
                    <option key={c} value={c} />
                  ))}
                </datalist>
              </div>

              <div className="modal-footer" style={{ marginTop: '10px' }}>
                <button type="button" className="btn-secondary" onClick={() => setModalOpen(false)}>
                  Hủy
                </button>
                <button type="submit" className="btn-primary" disabled={saving || uploading}>
                  {saving ? 'Đang lưu...' : form.id ? 'Cập nhật' : 'Thêm mới'}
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
