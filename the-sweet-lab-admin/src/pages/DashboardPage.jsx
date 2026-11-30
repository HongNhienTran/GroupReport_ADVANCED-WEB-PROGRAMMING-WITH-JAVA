import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  ArrowDownRight,
  ArrowRight,
  ArrowUpRight,
  BarChart3,
  CircleDollarSign,
  Flame,
  Layers,
  Package,
  PieChart,
  Receipt,
  RefreshCw,
  ShoppingBag,
  TrendingUp,
  Users,
} from 'lucide-react';
import { adminApi } from '../api/adminApi';
import AdminLayout from '../layouts/AdminLayout';

const ORDER_STATUS_CONFIG = [
  { key: 'PENDING', label: 'Chờ xác nhận', color: '#f59e0b', bg: '#fffbeb' },
  { key: 'CONFIRMED', label: 'Đã xác nhận', color: '#3b82f6', bg: '#eff6ff' },
  { key: 'SHIPPING', label: 'Đang giao hàng', color: '#8b5cf6', bg: '#f5f3ff' },
  { key: 'DELIVERED', label: 'Đã giao thành công', color: '#00875a', bg: '#ebf9f2' },
  { key: 'CANCELLED', label: 'Đã hủy', color: '#ef4444', bg: '#fef2f2' },
  { key: 'RETURNED', label: 'Hoàn trả', color: '#64748b', bg: '#f1f5f9' },
];

const CATEGORY_COLORS = ['#00875a', '#2563eb', '#8b5cf6', '#d97706', '#ec4899', '#06b6d4', '#64748b'];

function formatCurrency(amount) {
  if (amount == null) return '0đ';
  return `${new Intl.NumberFormat('vi-VN').format(Math.round(Number(amount)))}đ`;
}

function formatShortCurrency(amount) {
  const num = Number(amount || 0);
  if (num >= 1_000_000) return `${(num / 1_000_000).toFixed(1)}tr`;
  if (num >= 1_000) return `${Math.round(num / 1_000)}k`;
  return `${num}đ`;
}

function formatShortDate(dateStr) {
  if (!dateStr) return '';
  const parts = String(dateStr).split('-');
  if (parts.length === 3) {
    return `${parts[2]}/${parts[1]}`;
  }
  return dateStr;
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

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Nâng cấp DashboardPage với AOV, Badge % tăng trưởng, Phân bổ doanh thu theo danh mục và Tabs Top sản phẩm.
 */
function DashboardPage() {
  const [range, setRange] = useState('30');
  const [topTab, setTopTab] = useState('revenue'); // 'revenue' | 'sold'
  const [report, setReport] = useState({
    totalRevenue: 0,
    averageOrderValue: 0,
    revenueGrowthPercent: null,
    totalOrders: 0,
    totalUsers: 0,
    totalProducts: 0,
    ordersByStatus: {},
    revenueTrend: [],
    topSellingProducts: [],
    topRevenueProducts: [],
    revenueByCategory: [],
  });
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState('');

  const loadReport = async (selectedRange = range) => {
    setLoading(true);
    setError('');
    try {
      const params = {};
      if (selectedRange !== 'all') {
        params.fromDate = toIsoLocalDateTime(Number(selectedRange));
      }
      const res = await adminApi.getReportOverview(params);
      const data = res.data || {};
      setReport({
        totalRevenue: data.totalRevenue ?? 0,
        averageOrderValue: data.averageOrderValue ?? 0,
        revenueGrowthPercent: data.revenueGrowthPercent ?? null,
        totalOrders: data.totalOrders ?? 0,
        totalUsers: data.totalUsers ?? 0,
        totalProducts: data.totalProducts ?? 0,
        ordersByStatus: data.ordersByStatus || {},
        revenueTrend: data.revenueTrend || [],
        topSellingProducts: data.topSellingProducts || [],
        topRevenueProducts: data.topRevenueProducts || [],
        revenueByCategory: data.revenueByCategory || [],
      });
    } catch (err) {
      setError(err.response?.data?.message || 'Không thể tải dữ liệu báo cáo tổng quan');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadReport(range);
  }, [range]);

  const maxDailyRevenue = useMemo(() => {
    const values = (report.revenueTrend || []).map((item) => Number(item.revenue || 0));
    return Math.max(...values, 1);
  }, [report.revenueTrend]);

  const totalStatusOrders = useMemo(() => {
    return ORDER_STATUS_CONFIG.reduce(
      (sum, item) => sum + Number(report.ordersByStatus?.[item.key] || 0),
      0
    );
  }, [report.ordersByStatus]);

  const activeTopProducts = topTab === 'revenue' ? report.topRevenueProducts : report.topSellingProducts;

  return (
    <AdminLayout title="Tổng quan hệ thống">
      {error && <div className="error-banner">{error}</div>}

      {/* Filter Toolbar */}
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          flexWrap: 'wrap',
          gap: '12px',
          marginBottom: '20px',
        }}
      >
        <div>
          <h1 style={{ margin: 0, fontSize: '20px', fontWeight: 800 }}>Báo cáo kinh doanh</h1>
          <p style={{ margin: '4px 0 0', fontSize: '13px', color: 'var(--slate)' }}>
            Thống kê doanh thu, tình trạng đơn hàng và hiệu quả bán hàng từ dữ liệu thực tế.
          </p>
        </div>

        <div className="toolbar-group">
          <select
            className="select-input"
            value={range}
            onChange={(e) => setRange(e.target.value)}
            aria-label="Khoảng thời gian"
          >
            <option value="7">7 ngày gần nhất</option>
            <option value="30">30 ngày gần nhất</option>
            <option value="90">90 ngày gần nhất</option>
            <option value="all">Tất cả thời gian</option>
          </select>
          <button
            type="button"
            className="btn-secondary"
            onClick={() => loadReport(range)}
            disabled={loading}
          >
            <RefreshCw size={15} />
            <span>Làm mới</span>
          </button>
        </div>
      </div>

      {/* KPI Stat Cards (5 Cards) */}
      <div
        className="stats-grid"
        style={{
          gridTemplateColumns: 'repeat(auto-fit, minmax(210px, 1fr))',
          marginBottom: '24px',
        }}
      >
        {/* Card 1: Tổng doanh thu + % Tăng trưởng */}
        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng doanh thu</div>
            <div className="stat-value" style={{ fontSize: '22px', color: 'var(--emerald)' }}>
              {loading ? '...' : formatCurrency(report.totalRevenue)}
            </div>
            {report.revenueGrowthPercent != null && (
              <div
                style={{
                  marginTop: '6px',
                  display: 'inline-flex',
                  alignItems: 'center',
                  gap: '4px',
                  fontSize: '11.5px',
                  fontWeight: 700,
                  padding: '2px 8px',
                  borderRadius: '999px',
                  background: report.revenueGrowthPercent >= 0 ? 'var(--mint-bg)' : '#fef2f2',
                  color: report.revenueGrowthPercent >= 0 ? 'var(--emerald)' : '#dc2626',
                }}
              >
                {report.revenueGrowthPercent >= 0 ? (
                  <ArrowUpRight size={13} />
                ) : (
                  <ArrowDownRight size={13} />
                )}
                <span>
                  {report.revenueGrowthPercent > 0 ? '+' : ''}
                  {report.revenueGrowthPercent}% so với kỳ trước
                </span>
              </div>
            )}
          </div>
          <div className="stat-icon">
            <CircleDollarSign size={22} />
          </div>
        </div>

        {/* Card 2: Giá trị đơn hàng trung bình (AOV) */}
        <div className="stat-card">
          <div>
            <div className="stat-label">Giá trị đơn TB (AOV)</div>
            <div className="stat-value" style={{ fontSize: '22px', color: '#0284c7' }}>
              {loading ? '...' : formatCurrency(report.averageOrderValue)}
            </div>
            <div style={{ marginTop: '6px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Trung bình mỗi đơn hoàn tất
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#f0f9ff', color: '#0284c7' }}>
            <Receipt size={22} />
          </div>
        </div>

        {/* Card 3: Tổng đơn hàng */}
        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng đơn hàng</div>
            <div className="stat-value" style={{ fontSize: '22px' }}>
              {loading ? '...' : report.totalOrders}
            </div>
            <div style={{ marginTop: '6px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Trên toàn hệ thống
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#eff6ff', color: '#2563eb' }}>
            <ShoppingBag size={22} />
          </div>
        </div>

        {/* Card 4: Người dùng */}
        <div className="stat-card">
          <div>
            <div className="stat-label">Tài khoản người dùng</div>
            <div className="stat-value" style={{ fontSize: '22px' }}>
              {loading ? '...' : report.totalUsers}
            </div>
            <div style={{ marginTop: '6px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Khách hàng & quản trị viên
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#f5f3ff', color: '#7c3aed' }}>
            <Users size={22} />
          </div>
        </div>

        {/* Card 5: Tổng sản phẩm */}
        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng sản phẩm</div>
            <div className="stat-value" style={{ fontSize: '22px' }}>
              {loading ? '...' : report.totalProducts}
            </div>
            <div style={{ marginTop: '6px', fontSize: '11.5px', color: 'var(--slate)' }}>
              Bao gồm sản phẩm tạm ẩn
            </div>
          </div>
          <div className="stat-icon" style={{ background: '#fffbeb', color: '#d97706' }}>
            <Package size={22} />
          </div>
        </div>
      </div>

      {/* Charts Row: Revenue Trend + Order Status Breakdown */}
      <div
        style={{
          display: 'grid',
          gridTemplateColumns: 'repeat(auto-fit, minmax(340px, 1fr))',
          gap: '20px',
          marginBottom: '26px',
        }}
      >
        {/* Revenue Trend Bar Chart */}
        <div className="panel-card" style={{ display: 'flex', flexDirection: 'column' }}>
          <div className="panel-header">
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <TrendingUp size={18} color="var(--emerald)" />
              <h2>Xu hướng doanh thu theo ngày</h2>
            </div>
            <span style={{ fontSize: '12px', fontWeight: 600, color: 'var(--slate)' }}>
              {report.revenueTrend.length} ngày phát sinh
            </span>
          </div>

          <div style={{ padding: '22px', flex: 1, display: 'flex', flexDirection: 'column' }}>
            {loading ? (
              <div style={{ padding: '48px 0', textAlign: 'center', color: 'var(--slate)' }}>
                Đang tải biểu đồ...
              </div>
            ) : report.revenueTrend.length === 0 ? (
              <div style={{ padding: '48px 0', textAlign: 'center', color: 'var(--slate)' }}>
                Chưa có doanh thu trong khoảng thời gian này.
              </div>
            ) : (
              <div
                style={{
                  display: 'flex',
                  alignItems: 'flex-end',
                  gap: '14px',
                  height: '230px',
                  paddingTop: '28px',
                  paddingBottom: '8px',
                  borderBottom: '1px solid var(--border)',
                }}
              >
                {report.revenueTrend.map((point) => {
                  const value = Number(point.revenue || 0);
                  const heightPct = Math.max(8, Math.round((value / maxDailyRevenue) * 100));
                  return (
                    <div
                      key={point.date}
                      style={{
                        flex: 1,
                        minWidth: '48px',
                        height: '100%',
                        display: 'flex',
                        flexDirection: 'column',
                        justifyContent: 'flex-end',
                        alignItems: 'center',
                        gap: '8px',
                      }}
                      title={`Ngày ${point.date}: ${formatCurrency(value)} (${point.orderCount} đơn)`}
                    >
                      <span
                        style={{
                          fontSize: '11.5px',
                          fontWeight: 700,
                          color: 'var(--emerald-dark)',
                          whiteSpace: 'nowrap',
                        }}
                      >
                        {formatShortCurrency(value)}
                      </span>
                      <div
                        style={{
                          width: '100%',
                          maxWidth: '46px',
                          height: `${heightPct}%`,
                          borderRadius: '8px 8px 3px 3px',
                          background: 'linear-gradient(180deg, #00a86b 0%, #00875a 100%)',
                          transition: 'height 0.3s ease',
                        }}
                      />
                      <div style={{ textAlign: 'center' }}>
                        <div style={{ fontSize: '12px', fontWeight: 700, color: 'var(--navy)' }}>
                          {formatShortDate(point.date)}
                        </div>
                        <div style={{ fontSize: '11px', color: 'var(--slate)' }}>
                          {point.orderCount} đơn
                        </div>
                      </div>
                    </div>
                  );
                })}
              </div>
            )}
          </div>
        </div>

        {/* Order Status Distribution */}
        <div className="panel-card" style={{ display: 'flex', flexDirection: 'column' }}>
          <div className="panel-header">
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <BarChart3 size={18} color="var(--emerald)" />
              <h2>Tỷ lệ đơn hàng theo trạng thái</h2>
            </div>
            <Link to="/orders" style={{ fontSize: '12.5px', fontWeight: 700, color: 'var(--emerald)' }}>
              Xem đơn hàng →
            </Link>
          </div>

          <div style={{ padding: '20px 22px', display: 'flex', flexDirection: 'column', gap: '14px' }}>
            {totalStatusOrders > 0 && (
              <div
                style={{
                  display: 'flex',
                  height: '10px',
                  borderRadius: '999px',
                  overflow: 'hidden',
                  background: '#f1f5f9',
                  marginBottom: '4px',
                }}
              >
                {ORDER_STATUS_CONFIG.map((item) => {
                  const count = Number(report.ordersByStatus?.[item.key] || 0);
                  if (count === 0) return null;
                  const pct = (count / totalStatusOrders) * 100;
                  return (
                    <div
                      key={item.key}
                      style={{ width: `${pct}%`, background: item.color }}
                      title={`${item.label}: ${count} đơn (${Math.round(pct)}%)`}
                    />
                  );
                })}
              </div>
            )}

            {ORDER_STATUS_CONFIG.map((item) => {
              const count = Number(report.ordersByStatus?.[item.key] || 0);
              const pct = totalStatusOrders > 0 ? Math.round((count / totalStatusOrders) * 100) : 0;
              return (
                <div key={item.key}>
                  <div
                    style={{
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'space-between',
                      marginBottom: '5px',
                      fontSize: '13px',
                    }}
                  >
                    <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                      <span
                        style={{
                          width: '9px',
                          height: '9px',
                          borderRadius: '999px',
                          background: item.color,
                          display: 'inline-block',
                        }}
                      />
                      <span style={{ fontWeight: 600 }}>{item.label}</span>
                    </div>
                    <span style={{ fontWeight: 700, color: 'var(--navy)' }}>
                      {count}{' '}
                      <span style={{ fontWeight: 500, color: 'var(--slate)', fontSize: '12px' }}>
                        ({pct}%)
                      </span>
                    </span>
                  </div>
                  <div
                    style={{
                      height: '6px',
                      borderRadius: '999px',
                      background: '#f1f5f9',
                      overflow: 'hidden',
                    }}
                  >
                    <div
                      style={{
                        width: `${pct}%`,
                        height: '100%',
                        borderRadius: '999px',
                        background: item.color,
                        transition: 'width 0.3s ease',
                      }}
                    />
                  </div>
                </div>
              );
            })}
          </div>
        </div>
      </div>

      {/* Row 3: Revenue by Category Breakdown */}
      <div className="panel-card" style={{ marginBottom: '26px' }}>
        <div className="panel-header">
          <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
            <PieChart size={18} color="var(--emerald)" />
            <h2>Phân bổ doanh thu theo Danh mục sản phẩm</h2>
          </div>
          <span style={{ fontSize: '12px', fontWeight: 600, color: 'var(--slate)' }}>
            {report.revenueByCategory.length} danh mục
          </span>
        </div>

        <div style={{ padding: '22px' }}>
          {loading ? (
            <div style={{ padding: '24px', textAlign: 'center', color: 'var(--slate)' }}>
              Đang tải danh mục...
            </div>
          ) : report.revenueByCategory.length === 0 ? (
            <div style={{ padding: '24px', textAlign: 'center', color: 'var(--slate)' }}>
              Chưa có dữ liệu doanh thu danh mục.
            </div>
          ) : (
            <div>
              {/* Stacked Progress Bar */}
              <div
                style={{
                  display: 'flex',
                  height: '14px',
                  borderRadius: '999px',
                  overflow: 'hidden',
                  background: '#f1f5f9',
                  marginBottom: '20px',
                }}
              >
                {report.revenueByCategory.map((cat, idx) => {
                  const color = CATEGORY_COLORS[idx % CATEGORY_COLORS.length];
                  const pct = Math.max(0, cat.percentage || 0);
                  if (pct <= 0) return null;
                  return (
                    <div
                      key={cat.categoryId}
                      style={{
                        width: `${pct}%`,
                        background: color,
                        transition: 'width 0.3s ease',
                      }}
                      title={`${cat.categoryName}: ${formatCurrency(cat.revenue)} (${pct}%)`}
                    />
                  );
                })}
              </div>

              {/* Category Breakdown Grid */}
              <div
                style={{
                  display: 'grid',
                  gridTemplateColumns: 'repeat(auto-fit, minmax(240px, 1fr))',
                  gap: '16px',
                }}
              >
                {report.revenueByCategory.map((cat, idx) => {
                  const color = CATEGORY_COLORS[idx % CATEGORY_COLORS.length];
                  return (
                    <div
                      key={cat.categoryId}
                      style={{
                        padding: '14px 16px',
                        borderRadius: '12px',
                        border: '1px solid var(--border)',
                        background: '#fafbfc',
                        display: 'flex',
                        flexDirection: 'column',
                        gap: '6px',
                      }}
                    >
                      <div style={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
                          <span
                            style={{
                              width: '10px',
                              height: '10px',
                              borderRadius: '3px',
                              background: color,
                              display: 'inline-block',
                            }}
                          />
                          <span style={{ fontWeight: 700, fontSize: '13.5px' }}>{cat.categoryName}</span>
                        </div>
                        <span
                          style={{
                            fontWeight: 800,
                            fontSize: '12.5px',
                            color: color,
                            background: '#ffffff',
                            padding: '2px 8px',
                            borderRadius: '999px',
                            border: '1px solid var(--border)',
                          }}
                        >
                          {cat.percentage}%
                        </span>
                      </div>
                      <div style={{ display: 'flex', alignItems: 'baseline', justifyContent: 'space-between', marginTop: '2px' }}>
                        <span style={{ fontWeight: 800, fontSize: '15px', color: 'var(--navy)' }}>
                          {formatCurrency(cat.revenue)}
                        </span>
                        <span style={{ fontSize: '12px', color: 'var(--slate)' }}>
                          Đã bán: <strong>{cat.totalSold}</strong> sp
                        </span>
                      </div>
                    </div>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      </div>

      {/* Top Products Table with Revenue / Quantity Tabs & Link to Ranking */}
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
          <div style={{ display: 'flex', alignItems: 'center', gap: '14px', flexWrap: 'wrap' }}>
            <h2>Bảng xếp hạng Top sản phẩm</h2>
            <div
              style={{
                display: 'inline-flex',
                background: '#f1f5f9',
                padding: '3px',
                borderRadius: '8px',
                gap: '2px',
              }}
            >
              <button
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
                  gap: '6px',
                  background: topTab === 'revenue' ? '#ffffff' : 'transparent',
                  color: topTab === 'revenue' ? 'var(--emerald)' : 'var(--slate)',
                  boxShadow: topTab === 'revenue' ? '0 1px 3px rgba(0,0,0,0.08)' : 'none',
                }}
                onClick={() => setTopTab('revenue')}
              >
                <CircleDollarSign size={13} />
                <span>Theo Doanh thu</span>
              </button>
              <button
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
                  gap: '6px',
                  background: topTab === 'sold' ? '#ffffff' : 'transparent',
                  color: topTab === 'sold' ? 'var(--emerald)' : 'var(--slate)',
                  boxShadow: topTab === 'sold' ? '0 1px 3px rgba(0,0,0,0.08)' : 'none',
                }}
                onClick={() => setTopTab('sold')}
              >
                <Flame size={13} />
                <span>Theo Số lượng bán</span>
              </button>
            </div>
          </div>

          <div className="toolbar-group">
            <Link
              to="/products?tab=ranking"
              className="btn-primary"
              style={{
                display: 'inline-flex',
                alignItems: 'center',
                gap: '6px',
                fontSize: '13px',
                fontWeight: 700,
              }}
            >
              <span>Xem xếp hạng chi tiết</span>
              <ArrowRight size={15} />
            </Link>
          </div>
        </div>

        {loading ? (
          <div style={{ padding: '32px', textAlign: 'center', color: 'var(--slate)' }}>
            Đang tải dữ liệu...
          </div>
        ) : activeTopProducts.length === 0 ? (
          <div style={{ padding: '32px', textAlign: 'center', color: 'var(--slate)' }}>
            Chưa có dữ liệu sản phẩm trong khoảng thời gian này.
          </div>
        ) : (
          <table className="data-table">
            <thead>
              <tr>
                <th style={{ width: '64px' }}>Hạng</th>
                <th>Sản phẩm</th>
                <th>Danh mục</th>
                <th style={{ textAlign: 'right' }}>Số lượng đã bán</th>
                <th style={{ textAlign: 'right' }}>Doanh thu mang lại</th>
              </tr>
            </thead>
            <tbody>
              {activeTopProducts.map((p, index) => (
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
                        fontSize: '12.5px',
                        background: index === 0 ? '#fef3c7' : index === 1 ? '#f1f5f9' : '#f8fafc',
                        color: index === 0 ? '#b45309' : 'var(--navy)',
                      }}
                    >
                      #{index + 1}
                    </span>
                  </td>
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
                  <td style={{ textAlign: 'right' }}>
                    <span
                      className="status-pill"
                      style={{
                        background: topTab === 'sold' ? '#eff6ff' : undefined,
                        color: topTab === 'sold' ? '#2563eb' : undefined,
                      }}
                    >
                      {p.totalSold} sản phẩm
                    </span>
                  </td>
                  <td style={{ textAlign: 'right', fontWeight: 800, color: 'var(--emerald)' }}>
                    {formatCurrency(p.totalRevenue)}
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        )}
      </div>
    </AdminLayout>
  );
}

export default DashboardPage;
