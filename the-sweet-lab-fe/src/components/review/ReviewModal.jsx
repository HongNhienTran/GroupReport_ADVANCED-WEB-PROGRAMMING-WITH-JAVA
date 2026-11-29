import { useEffect, useRef, useState } from 'react';
import { X } from 'lucide-react';
import ReviewFields from './ReviewFields';

export default function ReviewModal({ item, fallbackImg, orderId, onClose, onCreated, onConflict }) {
  const dialog = useRef(null);
  const [busy, setBusy] = useState(false);
  useEffect(() => {
    const element = dialog.current;
    element.showModal();
    return () => element.close();
  }, []);
  return <dialog ref={dialog} className="review-dialog" aria-label="Đánh giá sản phẩm"
    onCancel={(event) => { event.preventDefault(); if (!busy) onClose(); }}>
    <header><h2>Đánh giá sản phẩm</h2>
      <button type="button" aria-label="Đóng" disabled={busy} onClick={onClose}><X /></button>
    </header>
    <div className="review-product">
      <img src={item.thumbnailUrl || fallbackImg} alt={item.productName}
        onError={(event) => { if (event.currentTarget.getAttribute('src') !== fallbackImg) event.currentTarget.src = fallbackImg; }} />
      <div><strong>{item.productName}</strong><small>Phân loại: {item.variantName}</small></div>
    </div>
    <ReviewFields orderId={orderId} productId={item.productId} onBusyChange={setBusy} onCreated={onCreated} onConflict={onConflict} />
  </dialog>;
}
