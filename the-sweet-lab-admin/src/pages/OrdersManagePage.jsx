import { useEffect, useMemo, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { Eye, RefreshCw } from 'lucide-react';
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
  const [pageInfo, setPageInfo] = useState({ page: 0, totalPages: 0, totalElements: 0 });
  const [statusFilter, setStatusFilter] = useState('');
  const [keyword, setKeyword] = useState('');
  const [page, setPage] = useState(0);
  const [reloadTick, setReloadTick] = useState(0);
  const [loading, setLoading] = useState(true);
  const [listError, setListError] = useState('');

  useEffect(() => {
    let active = true;
    const params = { page, size: 10 };
    if (statusFilter) {
      params.status = statusFilter;
    }
    if (keyword.trim()) {
      params.keyword = keyword.trim();
    }

    orderAdminApi
      .getOrders(params)
      .then((res) => {
        if (!active) return;
        const data = res?.data || {};
        setOrders(data.content || []);
        setPageInfo({
          page: data.page ?? 0,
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
  }, [page, statusFilter, keyword, reloadTick]);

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
                        <span>Xử lý</span>
                      </button>
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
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
              onClick={() => {
                setLoading(true);
                setPage((p) => Math.max(0, p - 1));
              }}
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
              onClick={() => {
                setLoading(true);
                setPage((p) => p + 1);
              }}
            >
              Sau
            </button>
          </div>
        )}
      </div>
    </AdminLayout>
  );
}

export default OrdersManagePage;
