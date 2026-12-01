import { useEffect, useState } from 'react';
import { Link, useNavigate, useSearchParams } from 'react-router-dom';
import {
  BarChart2,
  CircleDollarSign,
  Download,
  Eye,
  EyeOff,
  Flame,
  Layers,
  Package,
  Pencil,
  Plus,
  RefreshCw,
} from 'lucide-react';
import { adminApi } from '../api/adminApi';
import AdminLayout from '../layouts/AdminLayout';

const STATUS_META = {
  ACTIVE: {
    label: 'Đang bán',
    bg: 'var(--mint-bg)',
    color: 'var(--emerald)',
  },
  INACTIVE: {
    label: 'Tạm ẩn',
    bg: '#f1f5f9',
    color: '#64748b',
  },
  OUT_OF_STOCK: {
    label: 'Hết hàng',
    bg: '#fffbeb',
    color: '#d97706',
  },
};

function formatCurrency(amount) {
  if (amount == null) return '0đ';
  return `${new Intl.NumberFormat('vi-VN').format(Math.round(amount))}đ`;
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

function ProductsManagePage() {
  const navigate = useNavigate();
  const [searchParams, setSearchParams] = useSearchParams();
  const activeTab = searchParams.get('tab') === 'ranking' ? 'ranking' : 'list';

  const [categories, setCategories] = useState([]);

  // ================= TAB 1: DANH SÁCH SẢN PHẨM =================
  const [products, setProducts] = useState([]);
  const [pageInfo, setPageInfo] = useState({ page: 0, totalPages: 0, totalElements: 0 });
  const [keyword, setKeyword] = useState('');
  const [categoryId, setCategoryId] = useState('');
  const [status, setStatus] = useState('');
  const [page, setPage] = useState(0);
  const [loading, setLoading] = useState(true);
  const [updatingId, setUpdatingId] = useState(null);
  const [pageError, setPageError] = useState('');

  // ================= TAB 2: BẢNG XẾP HẠNG & HIỆU SUẤT =================
  const [rankings, setRankings] = useState([]);
  const [rankingPageInfo, setRankingPageInfo] = useState({ page: 0, totalPages: 0, totalElements: 0 });
  const [rankingRange, setRankingRange] = useState('30');
  const [rankingKeyword, setRankingKeyword] = useState('');
  const [rankingCategoryId, setRankingCategoryId] = useState('');
  const [rankingSortBy, setRankingSortBy] = useState('revenue');
  const [rankingSortDir, setRankingSortDir] = useState('desc');
  const [rankingPage, setRankingPage] = useState(0);
  const [rankingLoading, setRankingLoading] = useState(false);

  useEffect(() => {
    adminApi.getCategories().then((res) => setCategories(res.data || [])).catch(() => {});
  }, []);

  // Tải danh sách sản phẩm (Tab 1)
  const loadProducts = async () => {
    setLoading(true);
    try {
      const params = { page, size: 10, sortBy: 'id', sortDir: 'desc' };
      if (keyword.trim()) params.keyword = keyword.trim();
      if (categoryId) params.categoryId = Number(categoryId);
      if (status) params.status = status;
      const res = await adminApi.getProducts(params);
      const data = res.data || {};
      setProducts(data.content || []);
      setPageInfo({
        page: data.page ?? 0,
        totalPages: data.totalPages ?? 0,
        totalElements: data.totalElements ?? 0,
      });
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    if (activeTab === 'list') {
      loadProducts();
    }
  }, [page, keyword, categoryId, status, activeTab]);

  // Tải bảng xếp hạng & hiệu suất (Tab 2)
  const loadRankings = async () => {
    setRankingLoading(true);
    try {
      const params = {
        page: rankingPage,
        size: 10,
        sortBy: rankingSortBy,
        sortDir: rankingSortDir,
      };
      if (rankingRange !== 'all') {
        params.fromDate = toIsoLocalDateTime(Number(rankingRange));
      }
      if (rankingKeyword.trim()) params.keyword = rankingKeyword.trim();
      if (rankingCategoryId) params.categoryId = Number(rankingCategoryId);

      const res = await adminApi.getProductsPerformance(params);
      const data = res.data || {};
      setRankings(data.content || []);
      setRankingPageInfo({
        page: data.page ?? 0,
        totalPages: data.totalPages ?? 0,
        totalElements: data.totalElements ?? 0,
      });
    } finally {
      setRankingLoading(false);
    }
  };

  useEffect(() => {
    if (activeTab === 'ranking') {
      loadRankings();
    }
  }, [rankingPage, rankingRange, rankingKeyword, rankingCategoryId, rankingSortBy, rankingSortDir, activeTab]);

  const handleToggleHide = async (product) => {
    const isCurrentlyActive = product.status === 'ACTIVE';
    const nextStatus = isCurrentlyActive ? 'INACTIVE' : 'ACTIVE';
    const confirmMessage = isCurrentlyActive
      ? `Bạn có chắc chắn muốn ẩn sản phẩm "${product.name}"? Sản phẩm sẽ chuyển sang trạng thái "Tạm ẩn" và không còn hiển thị ở gian hàng.`
      : `Bạn có muốn hiển thị lại sản phẩm "${product.name}" trên gian hàng?`;

    if (!window.confirm(confirmMessage)) return;

    setUpdatingId(product.id);
    setPageError('');
    try {
      await adminApi.updateProductStatus(product.id, nextStatus);
      await loadProducts();
    } catch (err) {
      setPageError(err.response?.data?.message || 'Không thể cập nhật trạng thái sản phẩm');
    } finally {
      setUpdatingId(null);
    }
  };

  // Xuất file CSV cho bảng xếp hạng hiệu suất
  const handleExportCsv = () => {
    setPageError('');
    if (rankings.length === 0) {
      setPageError('Không có dữ liệu để xuất file CSV');
      return;
    }
    const headers = [
      'Hang',
      'Ma San Pham',
      'Ten San Pham',
      'Danh Muc',
      'So Bien The',
      'So Luong Da Ban',
      'Doanh Thu (VND)',
      'Dong Gop Doanh Thu (%)',
      'Luot Xem',
      'Ty Le Chuyen Doi (%)',
      'Ton Kho',
    ];

    const rows = rankings.map((p, idx) => [
      rankingPage * 10 + idx + 1,
      p.productId,
      `"${p.name.replace(/"/g, '""')}"`,
      `"${p.categoryName || ''}"`,
      p.variantCount,
      p.totalSold,
      Math.round(p.totalRevenue || 0),
      p.revenueSharePercent,
      p.viewCount,
      p.conversionRate,
      p.totalStock,
    ]);

    const csvContent = '\uFEFF' + [headers.join(','), ...rows.map((r) => r.join(','))].join('\r\n');
    const blob = new Blob([csvContent], { type: 'text/csv;charset=utf-8;' });
    const url = URL.createObjectURL(blob);
    const link = document.createElement('a');
    link.setAttribute('href', url);
    link.setAttribute('download', `Bao_cao_hieu_suat_san_pham_${new Date().toISOString().slice(0, 10)}.csv`);
    document.body.appendChild(link);
    link.click();
    document.body.removeChild(link);
  };

  return (
    <AdminLayout title="Quản lý & Hiệu suất sản phẩm">
      {pageError && (
        <div className="error-banner" style={{ marginBottom: '14px' }}>
          {pageError}
        </div>
      )}
      {/* Top Header Tabs */}
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          gap: '10px',
          marginBottom: '20px',
          borderBottom: '1px solid var(--border)',
          paddingBottom: '12px',
        }}
      >
        <button
          type="button"
          style={{
            border: 'none',
            outline: 'none',
            padding: '10px 18px',
            borderRadius: '10px',
            fontWeight: 800,
            fontSize: '14px',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            background: activeTab === 'list' ? 'var(--navy)' : '#f1f5f9',
            color: activeTab === 'list' ? '#ffffff' : 'var(--slate)',
            transition: 'all 0.2s ease',
          }}
          onClick={() => {
            setSearchParams({});
            setPage(0);
          }}
        >
          <Layers size={17} />
          <span>Danh sách sản phẩm</span>
        </button>

        <button
          type="button"
          style={{
            border: 'none',
            outline: 'none',
            padding: '10px 18px',
            borderRadius: '10px',
            fontWeight: 800,
            fontSize: '14px',
            cursor: 'pointer',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
            background: activeTab === 'ranking' ? 'var(--navy)' : '#f1f5f9',
            color: activeTab === 'ranking' ? '#ffffff' : 'var(--slate)',
            transition: 'all 0.2s ease',
          }}
          onClick={() => {
            setSearchParams({ tab: 'ranking' });
            setRankingPage(0);
          }}
        >
          <BarChart2 size={17} />
          <span>Bảng xếp hạng & Hiệu suất</span>
        </button>
      </div>

      {/* ======================= TAB 1: DANH SÁCH SẢN PHẨM ======================= */}
      {activeTab === 'list' && (
        <div className="panel-card">
          <div className="panel-header">
            <h2>Danh sách sản phẩm ({pageInfo.totalElements})</h2>
            <div className="toolbar-group">
              <input
                type="text"
                className="search-input"
                placeholder="Tìm tên, thành phần..."
                value={keyword}
                onChange={(e) => {
                  setKeyword(e.target.value);
                  setPage(0);
                }}
              />
              <select
                className="select-input"
                value={categoryId}
                onChange={(e) => {
                  setCategoryId(e.target.value);
                  setPage(0);
                }}
              >
                <option value="">Tất cả danh mục</option>
                {categories.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name}
                  </option>
                ))}
              </select>
              <select
                className="select-input"
                value={status}
                onChange={(e) => {
                  setStatus(e.target.value);
                  setPage(0);
                }}
              >
                <option value="">Tất cả trạng thái</option>
                <option value="ACTIVE">Đang bán</option>
                <option value="INACTIVE">Tạm ẩn</option>
                <option value="OUT_OF_STOCK">Hết hàng</option>
              </select>
              <Link to="/products/new" className="btn-primary">
                <Plus size={16} />
                <span>Thêm sản phẩm</span>
              </Link>
            </div>
          </div>

          {loading ? (
            <div style={{ padding: '32px', textAlign: 'center', color: 'var(--slate)' }}>
              Đang tải dữ liệu...
            </div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th>Sản phẩm</th>
                  <th>Danh mục</th>
                  <th>Nhãn hàng</th>
                  <th>Giá</th>
                  <th>Trạng thái</th>
                  <th style={{ textAlign: 'right' }}>Thao tác</th>
                </tr>
              </thead>
              <tbody>
                {products.length === 0 ? (
                  <tr>
                    <td colSpan={6} style={{ textAlign: 'center', padding: '36px', color: 'var(--slate)' }}>
                      Không tìm thấy sản phẩm nào
                    </td>
                  </tr>
                ) : (
                  products.map((p) => {
                    const meta = STATUS_META[p.status] || {
                      label: p.status,
                      bg: '#f1f5f9',
                      color: '#64748b',
                    };
                    const isHidden = p.status === 'INACTIVE';
                    const isUpdating = updatingId === p.id;

                    return (
                      <tr key={p.id}>
                        <td>
                          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                            <img src={p.thumbnailUrl} alt={p.name} className="thumb-sm" />
                            <div>
                              <div style={{ fontWeight: 700 }}>{p.name}</div>
                              <div style={{ fontSize: '12px', color: 'var(--slate)' }}>{p.slug}</div>
                            </div>
                          </div>
                        </td>
                        <td>{p.categoryName}</td>
                        <td>{p.brandName}</td>
                        <td style={{ fontWeight: 700 }}>{formatCurrency(p.minPrice)}</td>
                        <td>
                          <span
                            className="status-pill"
                            style={{
                              background: meta.bg,
                              color: meta.color,
                            }}
                          >
                            {meta.label}
                          </span>
                        </td>
                        <td style={{ textAlign: 'right' }}>
                          <div style={{ display: 'inline-flex', gap: '6px' }}>
                            <button
                              type="button"
                              className="icon-action-btn"
                              onClick={() => navigate(`/products/${p.id}/edit`)}
                              aria-label="Sửa"
                              title="Chỉnh sửa sản phẩm"
                            >
                              <Pencil size={15} />
                            </button>
                            <button
                              type="button"
                              className={`icon-action-btn ${isHidden ? '' : 'danger'}`}
                              onClick={() => handleToggleHide(p)}
                              disabled={isUpdating}
                              aria-label={isHidden ? 'Hiển thị' : 'Ẩn sản phẩm'}
                              title={isHidden ? 'Hiển thị lại sản phẩm' : 'Ẩn sản phẩm (chuyển sang Tạm ẩn)'}
                            >
                              {isHidden ? <Eye size={15} /> : <EyeOff size={15} />}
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

          {pageInfo.totalPages > 1 && (
            <div
              style={{
                padding: '14px 20px',
                display: 'flex',
                justifyContent: 'flex-end',
                gap: '8px',
                borderTop: '1px solid var(--border)',
              }}
            >
              <button
                type="button"
                className="btn-secondary"
                disabled={page === 0}
                onClick={() => setPage((p) => Math.max(0, p - 1))}
              >
                Trước
              </button>
              <span style={{ alignSelf: 'center', fontSize: '13px', fontWeight: 600 }}>
                Trang {pageInfo.page + 1} / {pageInfo.totalPages}
              </span>
              <button
                type="button"
                className="btn-secondary"
                disabled={page >= pageInfo.totalPages - 1}
                onClick={() => setPage((p) => p + 1)}
              >
                Sau
              </button>
            </div>
          )}
        </div>
      )}

      {/* ======================= TAB 2: BẢNG XẾP HẠNG & HIỆU SUẤT ======================= */}
      {activeTab === 'ranking' && (
        <div className="panel-card">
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
              <h2>Bảng xếp hạng hiệu suất ({rankingPageInfo.totalElements} sản phẩm)</h2>
              <p style={{ margin: '3px 0 0', fontSize: '12.5px', color: 'var(--slate)' }}>
                Phân tích sâu doanh thu, mức đóng góp, lượt xem và tỷ lệ chuyển đổi của từng sản phẩm.
              </p>
            </div>

            <div className="toolbar-group">
              <button
                type="button"
                className="btn-secondary"
                onClick={handleExportCsv}
                title="Xuất bảng xếp hạng ra file Excel CSV"
              >
                <Download size={15} />
                <span>Xuất CSV</span>
              </button>
              <button
                type="button"
                className="btn-secondary"
                onClick={loadRankings}
                disabled={rankingLoading}
              >
                <RefreshCw size={15} />
                <span>Làm mới</span>
              </button>
            </div>
          </div>

          {/* Filter Bar & Sort Shortcuts */}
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
                placeholder="Tìm tên, SKU..."
                value={rankingKeyword}
                onChange={(e) => {
                  setRankingKeyword(e.target.value);
                  setRankingPage(0);
                }}
              />
              <select
                className="select-input"
                value={rankingRange}
                onChange={(e) => {
                  setRankingRange(e.target.value);
                  setRankingPage(0);
                }}
              >
                <option value="7">7 ngày qua</option>
                <option value="30">30 ngày qua</option>
                <option value="90">90 ngày qua</option>
                <option value="all">Toàn bộ thời gian</option>
              </select>
              <select
                className="select-input"
                value={rankingCategoryId}
                onChange={(e) => {
                  setRankingCategoryId(e.target.value);
                  setRankingPage(0);
                }}
              >
                <option value="">Tất cả danh mục</option>
                {categories.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name}
                  </option>
                ))}
              </select>
            </div>

            {/* Quick Sort Tabs */}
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
                { key: 'revenue', label: 'Doanh thu', icon: CircleDollarSign },
                { key: 'sold', label: 'Số lượng bán', icon: Flame },
                { key: 'views', label: 'Lượt xem', icon: Eye },
                { key: 'stock', label: 'Tồn kho', icon: Package },
              ].map(({ key, label, icon: Icon }) => {
                const isActive = rankingSortBy === key;
                return (
                  <button
                    key={key}
                    type="button"
                    style={{
                      border: 'none',
                      outline: 'none',
                      padding: '6px 12px',
                      borderRadius: '6px',
                      fontSize: '12px',
                      fontWeight: 700,
                      cursor: 'pointer',
                      display: 'flex',
                      alignItems: 'center',
                      gap: '5px',
                      background: isActive ? 'var(--mint-bg)' : 'transparent',
                      color: isActive ? 'var(--emerald)' : 'var(--slate)',
                    }}
                    onClick={() => {
                      if (rankingSortBy === key) {
                        setRankingSortDir((prev) => (prev === 'desc' ? 'asc' : 'desc'));
                      } else {
                        setRankingSortBy(key);
                        setRankingSortDir('desc');
                      }
                      setRankingPage(0);
                    }}
                  >
                    <Icon size={13} />
                    <span>{label}</span>
                    {isActive && (
                      <span style={{ fontSize: '10px' }}>{rankingSortDir === 'desc' ? '↓' : '↑'}</span>
                    )}
                  </button>
                );
              })}
            </div>
          </div>

          {rankingLoading ? (
            <div style={{ padding: '36px', textAlign: 'center', color: 'var(--slate)' }}>
              Đang tính toán số liệu hiệu suất...
            </div>
          ) : (
            <table className="data-table">
              <thead>
                <tr>
                  <th style={{ width: '60px' }}>Hạng</th>
                  <th>Sản phẩm</th>
                  <th>Danh mục</th>
                  <th style={{ textAlign: 'right' }}>Đã bán</th>
                  <th style={{ textAlign: 'right' }}>Doanh thu & Đóng góp</th>
                  <th style={{ textAlign: 'right' }}>Lượt xem</th>
                  <th style={{ textAlign: 'right' }}>Chuyển đổi (CR)</th>
                  <th style={{ textAlign: 'right' }}>Tồn kho</th>
                </tr>
              </thead>
              <tbody>
                {rankings.length === 0 ? (
                  <tr>
                    <td colSpan={8} style={{ textAlign: 'center', padding: '36px', color: 'var(--slate)' }}>
                      Không có sản phẩm nào phù hợp tiêu chí lọc
                    </td>
                  </tr>
                ) : (
                  rankings.map((p, index) => {
                    const globalRank = rankingPage * 10 + index + 1;
                    const isTop1 = globalRank === 1;
                    const isTop2 = globalRank === 2;
                    const isTop3 = globalRank === 3;

                    return (
                      <tr key={p.productId}>
                        <td>
                          <span
                            style={{
                              display: 'inline-flex',
                              alignItems: 'center',
                              justifyContent: 'center',
                              width: '28px',
                              height: '28px',
                              borderRadius: '8px',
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
                            #{globalRank}
                          </span>
                        </td>
                        <td>
                          <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                            <img src={p.thumbnailUrl} alt={p.name} className="thumb-sm" />
                            <div>
                              <div style={{ fontWeight: 700 }}>{p.name}</div>
                              <div style={{ fontSize: '12px', color: 'var(--slate)' }}>
                                {p.variantCount} biến thể quy cách
                              </div>
                            </div>
                          </div>
                        </td>
                        <td>{p.categoryName}</td>
                        <td style={{ textAlign: 'right' }}>
                          <span className="status-pill" style={{ background: '#f0fdf4', color: '#16a34a' }}>
                            {p.totalSold} sp
                          </span>
                        </td>
                        <td style={{ textAlign: 'right' }}>
                          <div style={{ fontWeight: 800, color: 'var(--emerald)' }}>
                            {formatCurrency(p.totalRevenue)}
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
                                  width: `${Math.min(100, p.revenueSharePercent)}%`,
                                  height: '100%',
                                  background: 'var(--emerald)',
                                }}
                              />
                            </div>
                            <span style={{ fontSize: '11px', color: 'var(--slate)', fontWeight: 600 }}>
                              {p.revenueSharePercent}%
                            </span>
                          </div>
                        </td>
                        <td style={{ textAlign: 'right', fontWeight: 600 }}>
                          {p.viewCount > 0 ? (
                            <span>{p.viewCount}</span>
                          ) : (
                            <span style={{ color: 'var(--slate)' }}>—</span>
                          )}
                        </td>
                        <td style={{ textAlign: 'right' }}>
                          <span
                            style={{
                              fontWeight: 700,
                              fontSize: '12.5px',
                              color: p.conversionRate > 0 ? '#0284c7' : 'var(--slate)',
                            }}
                          >
                            {p.conversionRate > 0 ? `${p.conversionRate}%` : '—'}
                          </span>
                        </td>
                        <td style={{ textAlign: 'right' }}>
                          <span
                            style={{
                              fontWeight: 700,
                              fontSize: '13px',
                              color: p.totalStock < 10 ? '#dc2626' : 'var(--navy)',
                            }}
                          >
                            {p.totalStock}{' '}
                            {p.totalStock < 10 && (
                              <span style={{ fontSize: '11px', color: '#dc2626', display: 'block' }}>
                                Sắp hết
                              </span>
                            )}
                          </span>
                        </td>
                      </tr>
                    );
                  })
                )}
              </tbody>
            </table>
          )}

          {rankingPageInfo.totalPages > 1 && (
            <div
              style={{
                padding: '14px 20px',
                display: 'flex',
                justifyContent: 'flex-end',
                gap: '8px',
                borderTop: '1px solid var(--border)',
              }}
            >
              <button
                type="button"
                className="btn-secondary"
                disabled={rankingPage === 0}
                onClick={() => setRankingPage((p) => Math.max(0, p - 1))}
              >
                Trước
              </button>
              <span style={{ alignSelf: 'center', fontSize: '13px', fontWeight: 600 }}>
                Trang {rankingPageInfo.page + 1} / {rankingPageInfo.totalPages}
              </span>
              <button
                type="button"
                className="btn-secondary"
                disabled={rankingPage >= rankingPageInfo.totalPages - 1}
                onClick={() => setRankingPage((p) => p + 1)}
              >
                Sau
              </button>
            </div>
          )}
        </div>
      )}
    </AdminLayout>
  );
}

export default ProductsManagePage;
