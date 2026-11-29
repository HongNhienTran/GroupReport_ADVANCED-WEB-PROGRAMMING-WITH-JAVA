import { useState } from 'react';
import { useAuth } from '../../context/AuthContext';
import { notifyReviewCreated, useOrderReviewStatus } from '../../hooks/useOrderReviewStatus';
import ReviewModal from './ReviewModal';

function CustomerAction({ accountId, orderId, item, fallbackImg }) {
  const [open, setOpen] = useState(false);
  const [notice, setNotice] = useState('');
  const { rows, error, reload } = useOrderReviewStatus(accountId, item.productId);
  const purchase = rows?.find((row) => row.orderId === orderId && row.status === 'DELIVERED');
  return <div className="review-action">
    {error && <small role="alert">{error} <button type="button" onClick={reload}>Thử lại</button></small>}
    {purchase && <button className="review-button" type="button" disabled={purchase.reviewed}
      onClick={() => { setNotice(''); setOpen(true); }}>{purchase.reviewed ? 'Đã đánh giá' : 'Đánh giá sản phẩm'}</button>}
    {notice && <small role="status">{notice}</small>}
    {open && purchase && !purchase.reviewed && <ReviewModal orderId={orderId} item={item} fallbackImg={fallbackImg}
      onClose={() => setOpen(false)} onCreated={() => {
        notifyReviewCreated(accountId, item.productId, orderId);
        setOpen(false);
        setNotice('Đã gửi đánh giá.');
      }} onConflict={(message) => { setNotice(message); setOpen(false); reload(); }} />}
  </div>;
}

export default function OrderReviewAction(props) {
  const { user } = useAuth();
  if (user?.role !== 'CUSTOMER' || user.accountId == null || props.item.productId == null) return null;
  return <CustomerAction key={user.accountId} accountId={user.accountId} {...props} />;
}
