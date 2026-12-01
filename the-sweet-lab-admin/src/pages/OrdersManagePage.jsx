import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import {
  CheckCircle2,
  ChevronLeft,
  ChevronRight,
  CreditCard,
  Eye,
  MapPin,
  Package,
  RefreshCw,
  Truck,
  X,
} from 'lucide-react';
import { orderAdminApi } from '../api/orderAdminApi';
import { subscribeAdminOrderEvents } from '../api/realtimeApi';
import AdminLayout from '../layouts/AdminLayout';
import {
  ORDER_STATUS_META,
  PAYMENT_STATUS_META,
  SHIPMENT_STATUS_META,
  formatCurrency,
  formatDateTime,
} from '../utils/orderFormatters';

function Badge({ meta, fallback }) {
  const m = meta || { label: fallback || '—', bg: '#f1f5f9', color: '#334155' };
  return (
    <span
      className="status-pill"
      style={{
        background: m.bg,
        color: m.color,
        whiteSpace: 'nowrap',
      }}
    >
      {m.label}
    </span>
  );
}

/**
 * [PHÂN CÔNG: QUANG - Nhánh feat/quang-order-payment-shipment]
 * Nhiệm vụ: Trang Admin quản lý danh sách đơn hàng và điều hướng sang trang chi tiết xử lý.
 */
function OrdersManagePage() {
  const navigate = useNavigate();
  const [orders, setOrders] = useState([]);
  const [pageInfo, setPageInfo] = useState({ page: 0, size: 5, totalPages: 0, totalElements: 0 });
  const [statusFilter, setStatusFilter] = useState('');
  const [keyword, setKeyword] = useState('');
  const [page, setPage] = useState(0);
  const [pageSize, setPageSize] = useState(5);
  const [reloadTick, setReloadTick] = useState(0);
  const [loading, setLoading] = useState(true);
  const [listError, setListError] = useState('');

  useEffect(() => {
    let active = true;
    const params = { page, size: pageSize };
    if (statusFilter) {
      params.status = statusFilter;
    }

    orderAdminApi
      .getOrders(params)
      .then((res) => {
        if (!active) return;
        const data = res?.data || {};
        setOrders(data.content || []);
        setPageInfo({
          page: data.page ?? 0,
          size: data.size ?? pageSize,
          totalPages: data.totalPages ?? 0,
          totalElements: data.totalElements ?? 0,
        });
        setListError('');
      })
      .catch((err) => {
        if (!active) return;
        setListError(err?.response?.data?.message || 'Không thể tải danh sách đơn hàng.');
      })
      .finally(() => {
        if (active) setLoading(false);
      });

    return () => {
      active = false;
    };
  }, [page, pageSize, statusFilter, reloadTick]);

  useEffect(() => {
    return subscribeAdminOrderEvents((eventName, incomingOrder) => {
      if (!incomingOrder?.id) return;
      if (eventName === 'ORDER_CREATED') {
        setReloadTick((t) => t + 1);
        return;
      }
      setOrders((prev) =>
        prev.map((o) => (o.id === incomingOrder.id ? incomingOrder : o))
      );
    });
  }, []);

  // Lọc tức thì trên dữ liệu trang hiện tại theo mã đơn / tên khách / SĐT
  const displayedOrders = useMemo(() => {
    const q = keyword.trim().toLowerCase();
    if (!q) return orders;
    return orders.filter((o) => {
      const code = (o.orderCode || '').toLowerCase();
      const cust = (o.customerName || '').toLowerCase();
      const email = (o.customerEmail || '').toLowerCase();
      const recipient = (o.shippingRecipientName || '').toLowerCase();
      const phone = (o.shippingPhone || '').toLowerCase();
      return (
        code.includes(q) ||
        cust.includes(q) ||
        email.includes(q) ||
        recipient.includes(q) ||
        phone.includes(q)
      );
    });
  }, [orders, keyword]);

  const handleRefreshList = () => {
    setLoading(true);
    setReloadTick((t) => t + 1);
  };

  return (
    <AdminLayout title="Quản lý đơn hàng">
      <div className="panel-card">
        <div className="panel-header">
          <h2>Danh sách đơn hàng ({pageInfo.totalElements})</h2>

          <div className="toolbar-group">
            <input
              type="text"
              className="search-input"
              placeholder="Tìm mã đơn, tên khách, SĐT..."
              value={keyword}
              onChange={(e) => {
                setKeyword(e.target.value);
              }}
            />

            <select
              className="select-input"
              value={statusFilter}
              onChange={(e) => {
                setLoading(true);
                setStatusFilter(e.target.value);
                setPage(0);
              }}
            >
              <option value="">Tất cả trạng thái</option>
              {Object.entries(ORDER_STATUS_META).map(([key, meta]) => (
                <option key={key} value={key}>
                  {meta.label} ({key})
                </option>
              ))}
            </select>

            <button
              type="button"
              className="btn-secondary"
              onClick={handleRefreshList}
              disabled={loading}
            >
              <RefreshCw size={15} />
              <span>Làm mới</span>
            </button>
          </div>
        </div>

        {listError && (
          <div style={{ padding: '16px 22px 0' }}>
            <div className="error-banner">{listError}</div>
          </div>
        )}

        {loading ? (
          <div style={{ padding: '36px', textAlign: 'center', color: 'var(--slate)' }}>
            Đang tải danh sách đơn hàng...
          </div>
        ) : displayedOrders.length === 0 ? (
          <div style={{ padding: '44px 24px', textAlign: 'center', color: 'var(--slate)' }}>
            Không tìm thấy đơn hàng nào phù hợp.
          </div>
        ) : (
          <div style={{ overflowX: 'auto' }}>
            <table className="data-table">
              <thead>
                <tr>
                  <th>Mã đơn</th>
                  <th>Khách hàng</th>
                  <th>Tổng tiền</th>
                  <th>Thanh toán</th>
                  <th>Vận chuyển</th>
                  <th>Trạng thái đơn</th>
                  <th>Ngày đặt</th>
                  <th style={{ textAlign: 'right' }}>Thao tác</th>
                </tr>
              </thead>
              <tbody>
                {displayedOrders.map((order) => (
                  <tr key={order.id}>
                    <td>
                      <div style={{ fontWeight: 800, color: 'var(--navy)' }}>{order.orderCode}</div>
                      <div style={{ fontSize: '12px', color: 'var(--slate)' }}>
                        {order.totalQuantity || 0} sản phẩm
                      </div>
                    </td>
                    <td>
                      <div style={{ fontWeight: 700 }}>
                        {order.customerName || order.shippingRecipientName}
                      </div>
                      <div style={{ fontSize: '12px', color: 'var(--slate)' }}>
                        {order.shippingPhone}
                        {order.customerEmail ? ` • ${order.customerEmail}` : ''}
                      </div>
                    </td>
                    <td>
                      <div style={{ fontWeight: 800, color: 'var(--emerald)' }}>
                        {formatCurrency(order.totalAmount)}
                      </div>
                      {order.voucherCode && (
                        <div style={{ fontSize: '11.5px', color: 'var(--slate)' }}>
                          Mã: {order.voucherCode}
                        </div>
                      )}
                    </td>
                    <td>
                      <div style={{ fontSize: '12px', fontWeight: 700, marginBottom: '4px' }}>
                        {order.payment?.method === 'BANKING' ? 'BANKING' : 'COD'}
                      </div>
                      <Badge
                        meta={PAYMENT_STATUS_META[order.payment?.status]}
                        fallback={order.payment?.status}
                      />
                    </td>
                    <td>
                      <Badge
                        meta={SHIPMENT_STATUS_META[order.shipment?.status]}
                        fallback={order.shipment?.status}
                      />
                      {order.shipment?.trackingCode && (
                        <div style={{ fontSize: '11.5px', color: 'var(--slate)', marginTop: '3px' }}>
                          {order.shipment.trackingCode}
                        </div>
                      )}
                    </td>
                    <td>
                      <Badge meta={ORDER_STATUS_META[order.status]} fallback={order.status} />
                    </td>
                    <td style={{ fontSize: '12.5px', color: 'var(--slate)', whiteSpace: 'nowrap' }}>
                      {formatDateTime(order.createdAt)}
                    </td>
                    <td style={{ textAlign: 'right' }}>
                      <button
                        type="button"
                        className="btn-secondary"
                        style={{ padding: '6px 12px', fontSize: '12.5px' }}
                        onClick={() => navigate(`/orders/${order.id}`)}
                      >
                        <Eye size={14} />
                        <span>{['DELIVERED', 'CANCELLED', 'RETURNED'].includes(order.status) ? 'Xem chi tiết' : 'Xử lý'}</span>
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}

        {!loading && pageInfo.totalElements > 0 && (
          <div
            style={{
              padding: '14px 20px',
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              flexWrap: 'wrap',
              gap: '12px',
              borderTop: '1px solid var(--border)',
              background: '#fcfcfd',
            }}
          >
            <div style={{ display: 'flex', alignItems: 'center', gap: '12px', flexWrap: 'wrap' }}>
              <span style={{ fontSize: '13px', color: 'var(--slate)' }}>
                Hiển thị{' '}
                <strong style={{ color: 'var(--navy)' }}>
                  {pageInfo.page * pageInfo.size + 1}–
                  {Math.min((pageInfo.page + 1) * pageInfo.size, pageInfo.totalElements)}
                </strong>{' '}
                trong tổng số{' '}
                <strong style={{ color: 'var(--navy)' }}>{pageInfo.totalElements}</strong> đơn hàng
              </span>

              <select
                className="select-input"
                aria-label="Số đơn hàng mỗi trang"
                value={pageSize}
                onChange={(e) => {
                  setLoading(true);
                  setPageSize(Number(e.target.value));
                  setPage(0);
                }}
                style={{ padding: '6px 10px', fontSize: '12.5px' }}
              >
                <option value={5}>5 đơn / trang</option>
                <option value={10}>10 đơn / trang</option>
                <option value={20}>20 đơn / trang</option>
              </select>
            </div>

            {pageInfo.totalPages > 1 && (
              <div style={{ display: 'flex', alignItems: 'center', gap: '6px', flexWrap: 'wrap' }}>
                <button
                  type="button"
                  className="btn-secondary"
                  style={{ padding: '6px 10px' }}
                  disabled={page === 0}
                  onClick={() => {
                    setLoading(true);
                    setPage((p) => Math.max(0, p - 1));
                  }}
                  aria-label="Trang trước"
                >
                  <ChevronLeft size={15} />
                </button>

                {Array.from({ length: pageInfo.totalPages }, (_, idx) => {
                  const active = idx === pageInfo.page;
                  return (
                    <button
                      key={idx}
                      type="button"
                      onClick={() => {
                        if (idx === page) return;
                        setLoading(true);
                        setPage(idx);
                      }}
                      style={{
                        minWidth: '34px',
                        height: '34px',
                        padding: '0 10px',
                        borderRadius: '8px',
                        border: `1px solid ${active ? 'var(--emerald)' : 'var(--border)'}`,
                        background: active ? 'var(--emerald)' : '#ffffff',
                        color: active ? '#ffffff' : 'var(--navy)',
                        fontSize: '13px',
                        fontWeight: 700,
                      }}
                    >
                      {idx + 1}
                    </button>
                  );
                })}

                <button
                  type="button"
                  className="btn-secondary"
                  style={{ padding: '6px 10px' }}
                  disabled={page >= pageInfo.totalPages - 1}
                  onClick={() => {
                    setLoading(true);
                    setPage((p) => p + 1);
                  }}
                  aria-label="Trang sau"
                >
                  <ChevronRight size={15} />
                </button>
              </div>
            )}
          </div>
        )}
      </div>
    </AdminLayout>
  );
}

export default OrdersManagePage;
