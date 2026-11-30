import { useCallback, useEffect, useState } from 'react';
import { useNavigate, useParams } from 'react-router-dom';
import {
  ArrowLeft,
  CheckCircle2,
  CreditCard,
  MapPin,
  Package,
  RefreshCw,
  Truck,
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
  getAllowedOrderStatuses,
  getAllowedPaymentStatuses,
  getAllowedShipmentStatuses,
  toDatetimeLocalValue,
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
 * Trang chi tiết & xử lý đơn hàng, thanh toán và vận chuyển tại Admin Portal.
 */
function OrderDetailManagePage() {
  const { id } = useParams();
  const navigate = useNavigate();

  const [order, setOrder] = useState(null);
  const [loading, setLoading] = useState(true);
  const [errorMsg, setErrorMsg] = useState('');
  const [successMsg, setSuccessMsg] = useState('');

  const [statusForm, setStatusForm] = useState({ status: 'PENDING', note: '' });
  const [savingStatus, setSavingStatus] = useState(false);

  const [shipmentForm, setShipmentForm] = useState({
    carrier: '',
    trackingCode: '',
    status: 'PREPARING',
    estimatedDeliveryAt: '',
  });
  const [savingShipment, setSavingShipment] = useState(false);

  const [paymentForm, setPaymentForm] = useState({
    status: 'PENDING',
    transactionCode: '',
  });
  const [savingPayment, setSavingPayment] = useState(false);

  const syncFormsFromOrder = (data) => {
    if (!data) return;
    setStatusForm({
      status: data.status || 'PENDING',
      note: data.note || '',
    });
    setShipmentForm({
      carrier: data.shipment?.carrier || '',
      trackingCode: data.shipment?.trackingCode || '',
      status: data.shipment?.status || 'PREPARING',
      estimatedDeliveryAt: toDatetimeLocalValue(data.shipment?.estimatedDeliveryAt),
    });
    setPaymentForm({
      status: data.payment?.status || 'PENDING',
      transactionCode: data.payment?.transactionCode || '',
    });
  };

  const fetchOrderDetail = useCallback(async () => {
    setLoading(true);
    setErrorMsg('');
    try {
      const res = await orderAdminApi.getOrderById(id);
      if (res?.data) {
        setOrder(res.data);
        syncFormsFromOrder(res.data);
      } else {
        setErrorMsg('Không tìm thấy thông tin đơn hàng.');
      }
    } catch (err) {
      setErrorMsg(err?.response?.data?.message || 'Không thể tải chi tiết đơn hàng.');
    } finally {
      setLoading(false);
    }
  }, [id]);

  useEffect(() => {
    fetchOrderDetail();
  }, [fetchOrderDetail]);

  useEffect(() => {
    return subscribeAdminOrderEvents((eventName, incomingOrder) => {
      if (eventName === 'ORDER_UPDATED' && String(incomingOrder?.id) === String(id)) {
        setOrder(incomingOrder);
        syncFormsFromOrder(incomingOrder);
      }
    });
  }, [id]);

  const applyUpdatedOrder = (updatedOrder, message) => {
    setOrder(updatedOrder);
    syncFormsFromOrder(updatedOrder);
    setErrorMsg('');
    setSuccessMsg(message);
  };

  const handleUpdateOrderStatus = async (e) => {
    e.preventDefault();
    if (!order) return;
    setSavingStatus(true);
    setErrorMsg('');
    setSuccessMsg('');
    try {
      const res = await orderAdminApi.updateOrderStatus(order.id, {
        status: statusForm.status,
        note: statusForm.note.trim() || undefined,
      });
      if (res?.data) {
        applyUpdatedOrder(res.data, 'Đã cập nhật trạng thái đơn hàng thành công.');
      }
    } catch (err) {
      setErrorMsg(err?.response?.data?.message || 'Cập nhật trạng thái đơn hàng thất bại.');
    } finally {
      setSavingStatus(false);
    }
  };

  const handleUpdateShipment = async (e) => {
    e.preventDefault();
    if (!order) return;
    setSavingShipment(true);
    setErrorMsg('');
    setSuccessMsg('');
    try {
      const payload = {
        carrier: shipmentForm.carrier.trim() || undefined,
        trackingCode: shipmentForm.trackingCode.trim() || undefined,
        status: shipmentForm.status,
        estimatedDeliveryAt: shipmentForm.estimatedDeliveryAt
          ? `${shipmentForm.estimatedDeliveryAt}:00`.slice(0, 19)
          : null,
      };
      const res = await orderAdminApi.updateShipment(order.id, payload);
      if (res?.data) {
        applyUpdatedOrder(res.data, 'Đã cập nhật thông tin vận đơn thành công.');
      }
    } catch (err) {
      setErrorMsg(err?.response?.data?.message || 'Cập nhật vận đơn thất bại.');
    } finally {
      setSavingShipment(false);
    }
  };

  const submitPaymentUpdate = async (nextStatus, nextTxCode) => {
    if (!order) return;
    setSavingPayment(true);
    setErrorMsg('');
    setSuccessMsg('');
    try {
      const res = await orderAdminApi.updatePaymentStatus(order.id, {
        status: nextStatus,
        transactionCode: nextTxCode?.trim() || undefined,
      });
      if (res?.data) {
        applyUpdatedOrder(res.data, 'Đã cập nhật trạng thái thanh toán thành công.');
      }
    } catch (err) {
      setErrorMsg(err?.response?.data?.message || 'Cập nhật trạng thái thanh toán thất bại.');
    } finally {
      setSavingPayment(false);
    }
  };

  const handleUpdatePaymentForm = (e) => {
    e.preventDefault();
    submitPaymentUpdate(paymentForm.status, paymentForm.transactionCode);
  };

  const allowedOrderStatuses = order ? getAllowedOrderStatuses(order.status) : [];
  const isTerminalOrder =
    order?.status === 'DELIVERED' ||
    order?.status === 'CANCELLED' ||
    order?.status === 'RETURNED';
  const isPaymentLocked =
    order?.payment?.status === 'REFUNDED' ||
    (order?.status === 'DELIVERED' && order?.payment?.status === 'SUCCESS') ||
    (order?.status === 'CANCELLED' && order?.payment?.status !== 'SUCCESS');
  const allowedShipmentStatuses = order ? getAllowedShipmentStatuses(order.status) : [];
  const allowedPaymentStatuses = order
    ? getAllowedPaymentStatuses(order.status, order.payment?.status)
    : [];

  return (
    <AdminLayout title={order ? `Chi tiết đơn hàng ${order.orderCode}` : 'Chi tiết đơn hàng'}>
      <div
        style={{
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'space-between',
          gap: '12px',
          marginBottom: '16px',
          flexWrap: 'wrap',
        }}
      >
        <button
          type="button"
          className="btn-secondary"
          onClick={() => navigate('/orders')}
        >
          <ArrowLeft size={16} />
          <span>Quay lại danh sách đơn hàng</span>
        </button>

        <button
          type="button"
          className="btn-secondary"
          onClick={fetchOrderDetail}
          disabled={loading}
        >
          <RefreshCw size={15} />
          <span>Làm mới</span>
        </button>
      </div>

      {errorMsg && <div className="error-banner" style={{ marginBottom: '16px' }}>{errorMsg}</div>}

      {successMsg && (
        <div
          style={{
            background: 'var(--mint-bg)',
            border: '1px solid #bbf7d0',
            color: 'var(--emerald-dark)',
            padding: '10px 14px',
            borderRadius: '10px',
            fontSize: '13.5px',
            fontWeight: 600,
            marginBottom: '16px',
            display: 'flex',
            alignItems: 'center',
            gap: '8px',
          }}
        >
          <CheckCircle2 size={16} />
          <span>{successMsg}</span>
        </div>
      )}

      {loading && !order ? (
        <div className="panel-card" style={{ padding: '44px', textAlign: 'center', color: 'var(--slate)' }}>
          Đang tải chi tiết đơn hàng...
        </div>
      ) : !order ? (
        <div className="panel-card" style={{ padding: '44px', textAlign: 'center', color: 'var(--slate)' }}>
          Không tìm thấy đơn hàng yêu cầu.
        </div>
      ) : (
        <>
          {/* Header tóm tắt đơn hàng */}
          <div className="panel-card" style={{ padding: '18px 22px', marginBottom: '16px' }}>
            <div
              style={{
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'space-between',
                gap: '12px',
                flexWrap: 'wrap',
              }}
            >
              <div>
                <div style={{ display: 'flex', alignItems: 'center', gap: '10px', flexWrap: 'wrap' }}>
                  <h2 style={{ margin: 0, fontSize: '20px', fontWeight: 800 }}>
                    Đơn hàng {order.orderCode}
                  </h2>
                  <Badge meta={ORDER_STATUS_META[order.status]} fallback={order.status} />
                </div>
                <div style={{ fontSize: '13px', color: 'var(--slate)', marginTop: '6px' }}>
                  Đặt lúc: {formatDateTime(order.createdAt)} • Cập nhật:{' '}
                  {formatDateTime(order.updatedAt)}
                </div>
              </div>

              <div style={{ textAlign: 'right' }}>
                <div style={{ fontSize: '12px', color: 'var(--slate)' }}>Tổng thanh toán</div>
                <div style={{ fontSize: '22px', fontWeight: 800, color: 'var(--emerald)' }}>
                  {formatCurrency(order.totalAmount)}
                </div>
              </div>
            </div>
          </div>

          {/* Khối 1: Thông tin giao nhận & Khách hàng */}
          <div className="form-section-card" style={{ padding: '18px 22px', marginBottom: '16px' }}>
            <div className="form-section-title" style={{ marginBottom: '12px' }}>
              <span style={{ display: 'inline-flex', alignItems: 'center', gap: '8px' }}>
                <MapPin size={16} color="var(--emerald)" />
                Thông tin giao nhận &amp; Khách hàng
              </span>
            </div>
            <div className="form-grid" style={{ fontSize: '13.5px' }}>
              <div>
                <div style={{ color: 'var(--slate)', fontSize: '12px' }}>Người nhận</div>
                <div style={{ fontWeight: 700 }}>
                  {order.shippingRecipientName} • {order.shippingPhone}
                </div>
                <div style={{ color: '#334155', marginTop: '2px' }}>{order.shippingAddress}</div>
              </div>
              <div>
                <div style={{ color: 'var(--slate)', fontSize: '12px' }}>Tài khoản đặt hàng</div>
                <div style={{ fontWeight: 700 }}>
                  {order.customerName || 'Khách thành viên'}
                </div>
                <div style={{ color: '#334155', marginTop: '2px' }}>
                  {order.customerEmail || `User ID #${order.userId}`}
                </div>
              </div>
              {order.note && (
                <div className="form-group full">
                  <div
                    style={{
                      padding: '8px 12px',
                      borderRadius: '8px',
                      background: '#f8fafc',
                      border: '1px solid var(--border)',
                      fontSize: '13px',
                      color: '#475569',
                    }}
                  >
                    <strong>Ghi chú:</strong> {order.note}
                  </div>
                </div>
              )}
            </div>
          </div>

          {/* Khối 2: Danh sách sản phẩm trong đơn */}
          <div className="form-section-card" style={{ padding: '18px 22px', marginBottom: '16px' }}>
            <div className="form-section-title" style={{ marginBottom: '12px' }}>
              <span style={{ display: 'inline-flex', alignItems: 'center', gap: '8px' }}>
                <Package size={16} color="var(--emerald)" />
                Sản phẩm trong đơn ({order.totalQuantity || 0})
              </span>
            </div>

            <div style={{ overflowX: 'auto' }}>
              <table className="data-table" style={{ marginBottom: '12px' }}>
                <thead>
                  <tr>
                    <th>Sản phẩm</th>
                    <th>Phân loại</th>
                    <th>Đơn giá</th>
                    <th>SL</th>
                    <th style={{ textAlign: 'right' }}>Thành tiền</th>
                  </tr>
                </thead>
                <tbody>
                  {(order.items || []).map((item) => (
                    <tr key={item.id}>
                      <td>
                        <div style={{ display: 'flex', alignItems: 'center', gap: '10px' }}>
                          {item.thumbnailUrl ? (
                            <img
                              src={item.thumbnailUrl}
                              alt={item.productName}
                              className="thumb-sm"
                            />
                          ) : (
                            <div
                              className="thumb-sm"
                              style={{
                                display: 'flex',
                                alignItems: 'center',
                                justifyContent: 'center',
                                color: 'var(--slate)',
                                fontSize: '11px',
                              }}
                            >
                              SP
                            </div>
                          )}
                          <span style={{ fontWeight: 700 }}>{item.productName}</span>
                        </div>
                      </td>
                      <td>
                        <div>{item.variantName}</div>
                        {item.sku && (
                          <div style={{ fontSize: '11.5px', color: 'var(--slate)' }}>{item.sku}</div>
                        )}
                      </td>
                      <td>{formatCurrency(item.unitPrice)}</td>
                      <td style={{ fontWeight: 700 }}>×{item.quantity}</td>
                      <td style={{ textAlign: 'right', fontWeight: 700 }}>
                        {formatCurrency(item.lineTotal)}
                      </td>
                    </tr>
                  ))}
                </tbody>
              </table>
            </div>

            <div
              style={{
                display: 'flex',
                flexDirection: 'column',
                alignItems: 'flex-end',
                gap: '4px',
                fontSize: '13.5px',
                paddingTop: '8px',
                borderTop: '1px solid var(--border)',
              }}
            >
              <div>
                <span style={{ color: 'var(--slate)', marginRight: '16px' }}>Tạm tính:</span>
                <strong>{formatCurrency(order.subtotal)}</strong>
              </div>
              <div>
                <span style={{ color: 'var(--slate)', marginRight: '16px' }}>Phí vận chuyển:</span>
                <strong>{formatCurrency(order.shippingFee)}</strong>
              </div>
              {Number(order.discountAmount) > 0 && (
                <div style={{ color: 'var(--emerald)' }}>
                  <span style={{ marginRight: '16px' }}>
                    Giảm giá {order.voucherCode ? `(${order.voucherCode})` : ''}:
                  </span>
                  <strong>-{formatCurrency(order.discountAmount)}</strong>
                </div>
              )}
              <div style={{ fontSize: '16px', marginTop: '4px' }}>
                <strong style={{ marginRight: '16px' }}>Tổng thanh toán:</strong>
                <strong style={{ color: 'var(--emerald)', fontSize: '18px' }}>
                  {formatCurrency(order.totalAmount)}
                </strong>
              </div>
            </div>
          </div>

          {/* Grid 2 cột: Cập nhật OrderStatus & PaymentStatus */}
          <div className="form-grid" style={{ marginBottom: '16px' }}>
            <form
              onSubmit={handleUpdateOrderStatus}
              className="form-section-card"
              style={{ padding: '18px 22px', marginBottom: 0 }}
            >
              <div className="form-section-title" style={{ marginBottom: '12px' }}>
                <span>1. Trạng thái đơn hàng</span>
                <Badge meta={ORDER_STATUS_META[order.status]} fallback={order.status} />
              </div>

              <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                <div className="form-group">
                  <label>Chuyển trạng thái hợp lệ</label>
                  <select
                    value={statusForm.status}
                    disabled={isTerminalOrder}
                    onChange={(e) => setStatusForm({ ...statusForm, status: e.target.value })}
                  >
                    {allowedOrderStatuses.map((st) => (
                      <option key={st} value={st}>
                        {ORDER_STATUS_META[st]?.label || st} ({st})
                      </option>
                    ))}
                  </select>
                </div>

                  <div className="form-group">
                  <label>Ghi chú đơn hàng</label>
                  <input
                    placeholder="Ghi chú nội bộ / lý do cập nhật..."
                    disabled={isTerminalOrder}
                    value={statusForm.note}
                    onChange={(e) => setStatusForm({ ...statusForm, note: e.target.value })}
                  />
                </div>

                {isTerminalOrder ? (
                  <div style={{ fontSize: '12px', color: 'var(--slate)' }}>
                    Đơn hàng đang ở trạng thái cuối ({order.status}), không thể chuyển tiếp.
                  </div>
                ) : (
                  <button type="submit" className="btn-primary" disabled={savingStatus}>
                    {savingStatus ? 'Đang lưu...' : 'Cập nhật trạng thái đơn'}
                  </button>
                )}
              </div>
            </form>

            <form
              onSubmit={handleUpdatePaymentForm}
              className="form-section-card"
              style={{ padding: '18px 22px', marginBottom: 0 }}
            >
              <div className="form-section-title" style={{ marginBottom: '12px' }}>
                <span style={{ display: 'inline-flex', alignItems: 'center', gap: '6px' }}>
                  <CreditCard size={16} color="var(--emerald)" />
                  2. Thanh toán ({order.payment?.method || 'COD'})
                </span>
                <Badge
                  meta={PAYMENT_STATUS_META[order.payment?.status]}
                  fallback={order.payment?.status}
                />
              </div>

              <div style={{ display: 'flex', flexDirection: 'column', gap: '12px' }}>
                {order.payment?.method === 'BANKING' &&
                  order.payment?.status === 'PENDING' &&
                  order.status !== 'CANCELLED' && (
                    <button
                      type="button"
                      className="btn-primary"
                      disabled={savingPayment}
                      onClick={() =>
                        submitPaymentUpdate('SUCCESS', paymentForm.transactionCode)
                      }
                      style={{ justifyContent: 'center' }}
                    >
                      <CheckCircle2 size={15} />
                      <span>Xác nhận đã nhận tiền chuyển khoản</span>
                    </button>
                  )}

                <div className="form-group">
                  <label>Trạng thái thanh toán</label>
                  <select
                    value={paymentForm.status}
                    disabled={isPaymentLocked}
                    onChange={(e) =>
                      setPaymentForm({ ...paymentForm, status: e.target.value })
                    }
                  >
                    {allowedPaymentStatuses.map((ps) => (
                      <option key={ps} value={ps}>
                        {PAYMENT_STATUS_META[ps]?.label || ps} ({ps})
                      </option>
                    ))}
                  </select>
                </div>

                <div className="form-group">
                  <label>Mã giao dịch (Transaction Code)</label>
                  <input
                    placeholder="VD: VCB-99887766"
                    disabled={isPaymentLocked}
                    value={paymentForm.transactionCode}
                    onChange={(e) =>
                      setPaymentForm({ ...paymentForm, transactionCode: e.target.value })
                    }
                  />
                </div>

                {order.payment?.paidAt && (
                  <div style={{ fontSize: '12px', color: 'var(--slate)' }}>
                    Thanh toán lúc: {formatDateTime(order.payment.paidAt)}
                  </div>
                )}

                {isPaymentLocked ? (
                  <div style={{ fontSize: '12px', color: 'var(--slate)' }}>
                    Thông tin thanh toán đã khóa, không thể chỉnh sửa.
                  </div>
                ) : (
                  <button type="submit" className="btn-secondary" disabled={savingPayment}>
                    {savingPayment ? 'Đang cập nhật...' : 'Lưu thông tin thanh toán'}
                  </button>
                )}
              </div>
            </form>
          </div>

          {/* Khối 3: Cập nhật Vận đơn Shipment */}
          <form
            onSubmit={handleUpdateShipment}
            className="form-section-card"
            style={{ padding: '18px 22px', marginBottom: 0 }}
          >
            <div className="form-section-title" style={{ marginBottom: '12px' }}>
              <span style={{ display: 'inline-flex', alignItems: 'center', gap: '8px' }}>
                <Truck size={16} color="var(--emerald)" />
                3. Quản lý vận đơn (Shipment)
              </span>
              <Badge
                meta={SHIPMENT_STATUS_META[order.shipment?.status]}
                fallback={order.shipment?.status}
              />
            </div>

            <div className="form-grid">
              <div className="form-group">
                <label>Đơn vị vận chuyển (Carrier)</label>
                <input
                  list="carrier-options"
                  placeholder="VD: Giao Hàng Nhanh"
                  disabled={isTerminalOrder}
                  value={shipmentForm.carrier}
                  onChange={(e) =>
                    setShipmentForm({ ...shipmentForm, carrier: e.target.value })
                  }
                />
                <datalist id="carrier-options">
                  <option value="Giao Hàng Nhanh" />
                  <option value="Giao Hàng Tiết Kiệm" />
                  <option value="Viettel Post" />
                  <option value="Ahamove Hỏa Tốc" />
                </datalist>
              </div>

              <div className="form-group">
                <label>Mã vận đơn (Tracking Code)</label>
                <input
                  placeholder="VD: GHN-10025"
                  disabled={isTerminalOrder}
                  value={shipmentForm.trackingCode}
                  onChange={(e) =>
                    setShipmentForm({ ...shipmentForm, trackingCode: e.target.value })
                  }
                />
              </div>

              <div className="form-group">
                <label>Trạng thái giao hàng</label>
                <select
                  disabled={isTerminalOrder}
                  value={shipmentForm.status}
                  onChange={(e) =>
                    setShipmentForm({ ...shipmentForm, status: e.target.value })
                  }
                >
                  {allowedShipmentStatuses.map((ss) => (
                    <option key={ss} value={ss}>
                      {SHIPMENT_STATUS_META[ss]?.label || ss} ({ss})
                    </option>
                  ))}
                </select>
              </div>

              <div className="form-group">
                <label>Dự kiến giao hàng</label>
                <input
                  type="datetime-local"
                  disabled={isTerminalOrder}
                  value={shipmentForm.estimatedDeliveryAt}
                  onChange={(e) =>
                    setShipmentForm({
                      ...shipmentForm,
                      estimatedDeliveryAt: e.target.value,
                    })
                  }
                />
              </div>
            </div>

            {(order.shipment?.shippedAt || order.shipment?.deliveredAt) && (
              <div
                style={{
                  display: 'flex',
                  gap: '20px',
                  flexWrap: 'wrap',
                  fontSize: '12px',
                  color: 'var(--slate)',
                  marginTop: '10px',
                }}
              >
                {order.shipment.shippedAt && (
                  <span>
                    Bàn giao VC: <strong>{formatDateTime(order.shipment.shippedAt)}</strong>
                  </span>
                )}
                {order.shipment.deliveredAt && (
                  <span>
                    Giao thành công:{' '}
                    <strong>{formatDateTime(order.shipment.deliveredAt)}</strong>
                  </span>
                )}
              </div>
            )}

            {isTerminalOrder ? (
              <div style={{ marginTop: '12px', fontSize: '12.5px', color: 'var(--slate)' }}>
                Đơn hàng đang ở trạng thái cuối ({order.status}), thông tin vận đơn đã khóa không thể chỉnh sửa.
              </div>
            ) : (
              <div style={{ marginTop: '14px', display: 'flex', justifyContent: 'flex-end' }}>
                <button type="submit" className="btn-primary" disabled={savingShipment}>
                  {savingShipment ? 'Đang cập nhật vận đơn...' : 'Lưu & Đồng bộ vận đơn'}
                </button>
              </div>
            )}
          </form>
        </>
      )}
    </AdminLayout>
  );
}

export default OrderDetailManagePage;
