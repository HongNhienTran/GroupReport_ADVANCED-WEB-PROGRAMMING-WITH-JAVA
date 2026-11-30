export const ORDER_STATUS_META = {
  PENDING: { label: 'Chờ xác nhận', bg: '#fef3c7', color: '#b45309' },
  CONFIRMED: { label: 'Đã xác nhận', bg: '#dbeafe', color: '#1d4ed8' },
  SHIPPING: { label: 'Đang giao hàng', bg: '#e0e7ff', color: '#4338ca' },
  DELIVERED: { label: 'Đã giao hàng', bg: '#dcfce7', color: '#15803d' },
  CANCELLED: { label: 'Đã hủy', bg: '#fee2e2', color: '#dc2626' },
  RETURNED: { label: 'Đã hoàn trả', bg: '#f1f5f9', color: '#475569' },
};

export const PAYMENT_STATUS_META = {
  PENDING: { label: 'Chờ thanh toán', bg: '#fef3c7', color: '#b45309' },
  SUCCESS: { label: 'Đã thanh toán', bg: '#dcfce7', color: '#15803d' },
  FAILED: { label: 'Thất bại / Đã hủy', bg: '#fee2e2', color: '#dc2626' },
  REFUNDED: { label: 'Đã hoàn tiền', bg: '#e0f2fe', color: '#0369a1' },
};

export const SHIPMENT_STATUS_META = {
  PREPARING: { label: 'Chuẩn bị hàng', bg: '#f1f5f9', color: '#334155' },
  IN_TRANSIT: { label: 'Đang vận chuyển', bg: '#e0e7ff', color: '#4338ca' },
  DELIVERED: { label: 'Đã giao hàng', bg: '#dcfce7', color: '#15803d' },
  FAILED: { label: 'Giao thất bại', bg: '#fee2e2', color: '#dc2626' },
  RETURNED: { label: 'Đã hoàn kho', bg: '#fef3c7', color: '#b45309' },
};

export function formatCurrency(amount) {
  if (amount == null) return '0đ';
  return `${new Intl.NumberFormat('vi-VN').format(Math.round(Number(amount)))}đ`;
}

export function formatDateTime(value) {
  if (!value) return '—';
  const d = new Date(value);
  if (Number.isNaN(d.getTime())) return value;
  return d.toLocaleString('vi-VN', {
    hour: '2-digit',
    minute: '2-digit',
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
  });
}

export function toDatetimeLocalValue(isoString) {
  if (!isoString) return '';
  const d = new Date(isoString);
  if (Number.isNaN(d.getTime())) return '';
  const pad = (n) => String(n).padStart(2, '0');
  return `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}T${pad(d.getHours())}:${pad(d.getMinutes())}`;
}

export function getAllowedOrderStatuses(currentStatus) {
  switch (currentStatus) {
    case 'PENDING':
      return ['PENDING', 'CONFIRMED', 'CANCELLED'];
    case 'CONFIRMED':
      return ['CONFIRMED', 'SHIPPING', 'CANCELLED'];
    case 'SHIPPING':
      return ['SHIPPING', 'DELIVERED', 'RETURNED'];
    case 'DELIVERED':
      return ['DELIVERED'];
    case 'CANCELLED':
      return ['CANCELLED'];
    case 'RETURNED':
      return ['RETURNED'];
    default:
      return ['PENDING'];
  }
}

export function getAllowedShipmentStatuses(orderStatus) {
  switch (orderStatus) {
    case 'CANCELLED':
      return ['FAILED'];
    case 'RETURNED':
      return ['RETURNED'];
    case 'DELIVERED':
      return ['DELIVERED'];
    case 'SHIPPING':
      return ['PREPARING', 'IN_TRANSIT', 'DELIVERED', 'FAILED', 'RETURNED'];
    default:
      return ['PREPARING', 'IN_TRANSIT', 'DELIVERED', 'FAILED'];
  }
}

export function getAllowedPaymentStatuses(orderStatus, currentPaymentStatus) {
  if (currentPaymentStatus === 'REFUNDED') {
    return ['REFUNDED'];
  }
  if (orderStatus === 'DELIVERED' && currentPaymentStatus === 'SUCCESS') {
    return ['SUCCESS'];
  }
  if (orderStatus === 'CANCELLED') {
    return currentPaymentStatus === 'SUCCESS' ? ['SUCCESS', 'REFUNDED'] : ['PENDING', 'FAILED'];
  }
  if (currentPaymentStatus === 'SUCCESS') {
    return ['SUCCESS', 'REFUNDED'];
  }
  return ['PENDING', 'SUCCESS', 'FAILED'];
}
