import { Heart } from 'lucide-react';
import { Link } from 'react-router-dom';
import { useWishlist } from '../../context/WishlistContext';

export default function WishlistButton({ productId, detail = false }) {
  const { isAuthenticated, isFavorite, loading, loadError, pending, retry, toggle } = useWishlist();
  const className = detail ? 'icon-badge-btn wishlist-detail-btn' : 'wishlist-btn';
  const size = detail ? 18 : 15;

  if (!isAuthenticated) {
    return (
      <Link to="/login" className={className} aria-label="Đăng nhập để lưu yêu thích" title="Đăng nhập để lưu yêu thích">
        <Heart size={size} />
      </Link>
    );
  }

  const saved = isFavorite(productId);
  const busy = loading || pending.has(productId);
  const label = busy ? 'Đang tải trạng thái yêu thích'
    : loadError ? 'Thử tải lại danh sách yêu thích'
      : saved ? 'Bỏ yêu thích' : 'Thêm vào yêu thích';

  return (
    <button
      type="button"
      className={`${className}${saved ? ' wishlist-saved' : ''}`}
      aria-label={label}
      title={loadError || label}
      aria-pressed={saved}
      disabled={busy}
      onClick={loadError ? retry : () => toggle(productId)}
    >
      <Heart size={size} fill={saved ? 'currentColor' : 'none'} />
    </button>
  );
}
