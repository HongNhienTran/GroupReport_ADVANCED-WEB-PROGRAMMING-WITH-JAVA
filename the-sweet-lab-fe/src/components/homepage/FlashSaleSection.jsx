import { useState } from 'react';
import { Link } from 'react-router-dom';
import { Plus } from 'lucide-react';
import { useActiveFlashSales } from '../../hooks/useActiveFlashSales';
import WishlistButton from '../common/WishlistButton';
import { useCart } from '../../context/CartContext';
import { getCategoryImage } from '../../utils/format';
import { flashDiscountPercent } from '../../utils/flashSalePricing';

const currency = new Intl.NumberFormat('vi-VN', { style: 'currency', currency: 'VND', maximumFractionDigits: 2 });

function OfferCard({ offer, saleId, endsAt }) {
  const { addToCart } = useCart();
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');
  const query = new URLSearchParams({ saleId, variantId: offer.variantId });
  const href = `/products/${encodeURIComponent(offer.slug)}?${query}`;
  const percent = flashDiscountPercent(offer);
  const fallbackImage = getCategoryImage();
  async function add() {
    if (Date.now() >= Date.parse(endsAt)) return setMessage('Chương trình đã kết thúc.');
    setBusy(true);
    try {
      const cart = await addToCart({ saleId, variantId: offer.variantId, quantity: 1 });
      const line = cart.items.find((item) => item.variantId === offer.variantId);
      setMessage(line && Number(line.unitPrice) !== Number(offer.flashSalePrice)
        ? `Đã thêm vào giỏ với giá ${currency.format(line.unitPrice)}. Vui lòng kiểm tra lại giá trong giỏ.`
        : 'Đã thêm vào giỏ hàng.');
    } catch (err) {
      setMessage(err.response?.data?.message || 'Không thể thêm biến thể này vào giỏ.');
    } finally {
      setBusy(false);
    }
  }

  return <article className="product-card">
    <div className="product-card-media">
      <Link to={href}><img src={offer.thumbnailUrl || fallbackImage} alt={offer.productName}
        onError={(e) => { if (e.currentTarget.getAttribute('src') !== fallbackImage) e.currentTarget.src = fallbackImage; }} /></Link>
      <span className="discount-badge">-{percent}%</span><WishlistButton productId={offer.productId} />
    </div>
    <Link className="product-title" to={href}>{offer.productName}</Link>
    <div className="product-nutrition-line">{offer.variantName} · Còn {offer.remaining} suất</div>
    <div className="product-card-footer">
      <div><div className="price-current">{currency.format(offer.flashSalePrice)}</div>
        <del className="price-original">{currency.format(offer.regularPrice)}</del></div>
      <button className="add-cart-btn" type="button" disabled={busy} onClick={add}
        aria-label={`Thêm ${offer.productName}, ${offer.variantName} vào giỏ`}><Plus size={18} /></button>
    </div>
    {message && <small role="status">{message}</small>}
  </article>;
}

function Countdown({ seconds }) {
  const units = [[Math.floor(seconds / 3600), 'GIỜ'], [Math.floor(seconds / 60) % 60, 'PHÚT'], [seconds % 60, 'GIÂY']];
  return <div className="flash-sale-timer-wrap"><div className="timer-label">KẾT THÚC TRONG</div>
    <div className="timer-boxes">{units.map(([value, label]) => <div className="timer-unit" key={label}>
      <div className="timer-box">{String(value).padStart(2, '0')}</div><small>{label}</small>
    </div>)}</div>
  </div>;
}

export default function FlashSaleSection() {
  const { sales, error, live, now, retry } = useActiveFlashSales();
  return <section id="flash-sale" className="flash-sale-section"><div className="container">
    {error ? <p role="alert">Không tải được Flash Sale. <button className="view-all-btn"
      onClick={retry}>Thử lại</button></p>
      : sales === null ? <p role="status">Đang tải Flash Sale…</p>
      : !live.length ? <p>{sales.length ? 'Flash Sale đã kết thúc.' : 'Hiện chưa có Flash Sale đang diễn ra.'}</p>
      : live.map((sale) => <div key={sale.id}>
        <div className="flash-sale-banner"><div className="flash-sale-left"><div>
          <div className="flash-sale-kicker">FLASH SALE</div><h2 className="flash-sale-heading">{sale.title}</h2>
        </div></div><Countdown seconds={Math.ceil((Date.parse(sale.endsAt) - now) / 1000)} /></div>
        {sale.items.length ? <div className="product-grid-4">{sale.items.map((offer) =>
          <OfferCard key={offer.variantId} offer={offer} saleId={sale.id} endsAt={sale.endsAt} />)}</div>
          : <p>Chương trình hiện đã hết suất hoặc không còn biến thể đủ điều kiện.</p>}
      </div>)}
  </div></section>;
}
