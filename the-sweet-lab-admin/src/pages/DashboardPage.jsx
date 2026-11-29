import { useEffect, useMemo, useState } from 'react';
import { Link } from 'react-router-dom';
import {
  BarChart3,
  CircleDollarSign,
  Package,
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
 * Nhiệm vụ: Nâng cấp DashboardPage với số liệu thật, biểu đồ doanh thu, trạng thái đơn hàng và top sản phẩm bán chạy.
 */
function DashboardPage() {
  const [range, setRange] = useState('30');
  const [report, setReport] = useState({
    totalRevenue: 0,
    totalOrders: 0,
    totalUsers: 0,
    totalProducts: 0,
    ordersByStatus: {},
    revenueTrend: [],
    topSellingProducts: [],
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
        totalOrders: data.totalOrders ?? 0,
        totalUsers: data.totalUsers ?? 0,
        totalProducts: data.totalProducts ?? 0,
        ordersByStatus: data.ordersByStatus || {},
        revenueTrend: data.revenueTrend || [],
        topSellingProducts: data.topSellingProducts || [],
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

      {/* KPI Stat Cards */}
      <div className="stats-grid">
        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng doanh thu</div>
            <div className="stat-value" style={{ fontSize: '24px', color: 'var(--emerald)' }}>
              {loading ? '...' : formatCurrency(report.totalRevenue)}
            </div>
          </div>
          <div className="stat-icon">
            <CircleDollarSign size={22} />
          </div>
        </div>

        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng đơn hàng</div>
            <div className="stat-value">{loading ? '...' : report.totalOrders}</div>
          </div>
          <div className="stat-icon" style={{ background: '#eff6ff', color: '#2563eb' }}>
            <ShoppingBag size={22} />
          </div>
        </div>

        <div className="stat-card">
          <div>
            <div className="stat-label">Tài khoản người dùng</div>
            <div className="stat-value">{loading ? '...' : report.totalUsers}</div>
          </div>
          <div className="stat-icon" style={{ background: '#f5f3ff', color: '#7c3aed' }}>
            <Users size={22} />
          </div>
        </div>

        <div className="stat-card">
          <div>
            <div className="stat-label">Tổng sản phẩm</div>
            <div className="stat-value">{loading ? '...' : report.totalProducts}</div>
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
              {report.revenueTrend.length} ngày có phát sinh doanh thu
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
            {/* Segmented Overview Bar */}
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

      {/* Top Selling Products Table */}
      <div className="panel-card">
        <div className="panel-header">
          <h2>Top sản phẩm bán chạy nhất</h2>
          <div className="toolbar-group">
            <Link to="/users" className="btn-secondary">
              Quản lý người dùng
            </Link>
            <Link to="/products" className="btn-primary">
              Quản lý sản phẩm
            </Link>
          </div>
        </div>

        {loading ? (
          <div style={{ padding: '32px', textAlign: 'center', color: 'var(--slate)' }}>
            Đang tải dữ liệu...
          </div>
        ) : report.topSellingProducts.length === 0 ? (
          <div style={{ padding: '32px', textAlign: 'center', color: 'var(--slate)' }}>
            Chưa có dữ liệu sản phẩm bán chạy.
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
              {report.topSellingProducts.map((p, index) => (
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
                    <span className="status-pill">{p.totalSold} sản phẩm</span>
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
