import { useRef, useState } from 'react';
import { Star } from 'lucide-react';
import { reviewApi, reviewError } from '../../api/reviewApi';
import '../../styles/review.css';

export default function ReviewFields({ productId, orderId, onCreated, onConflict, onBusyChange }) {
  const [rating, setRating] = useState(0);
  const [comment, setComment] = useState('');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const sending = useRef(false);

  async function submit(event) {
    event.preventDefault();
    if (!rating || sending.current) return;
    if (new TextEncoder().encode(comment.trim()).length > 65535) {
      setError('Nhận xét vượt quá giới hạn 65.535 byte.');
      return;
    }
    sending.current = true;
    setBusy(true);
    onBusyChange?.(true);
    setError('');
    try {
      const { data } = await reviewApi.create(productId, { orderId, rating, comment: comment.trim() });
      onCreated(data);
    } catch (err) {
      const message = reviewError(err);
      setError(message);
      if ([403, 409].includes(err.response?.status)) onConflict(message);
    } finally {
      sending.current = false;
      setBusy(false);
      onBusyChange?.(false);
    }
  }
  return <form onSubmit={submit} className="review-form" aria-busy={busy}>
    <fieldset disabled={busy}>
      <legend>Số sao</legend>
      <div className="review-stars">{[1,2,3,4,5].map((score) => <label key={score}>
        <input type="radio" name="rating" value={score} aria-label={`${score} sao`} checked={rating === score} onChange={() => setRating(score)} />
        <Star size={30} fill={score <= rating ? 'currentColor' : 'none'} aria-hidden="true" />
      </label>)}</div>
      <label>Nhận xét <textarea rows={3} value={comment} onChange={(e) => setComment(e.target.value)} /></label>
      {error && <p role="alert" className="review-error">{error}</p>}
      <button className="review-button" type="submit" disabled={!rating || busy}>{busy ? 'Đang gửi…' : 'Gửi đánh giá'}</button>
    </fieldset>
  </form>;
}
