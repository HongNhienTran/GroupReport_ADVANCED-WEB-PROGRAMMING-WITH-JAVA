import { useMemo, useState } from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { ArrowRight, ShoppingBag, Trash2 } from 'lucide-react';
import { useAuth } from '../context/AuthContext';
import { useCart } from '../context/CartContext';
import MainLayout from '../layouts/MainLayout';
import { formatCurrency, getCategoryImage } from '../utils/format';

const CHECKOUT_SELECTED_STORAGE_KEY = 'checkoutSelectedVariantIds';

function CartPage() {
  const { isAuthenticated } = useAuth();
  const { cart, updateQuantity, removeFromCart, clearCart } = useCart();
  const navigate = useNavigate();

  // Lưu danh sách variantId bị bỏ chọn để mặc định toàn bộ sản phẩm trong giỏ đều được chọn
  const [deselectedIds, setDeselectedIds] = useState([]);
  const [removingSelected, setRemovingSelected] = useState(false);

  const items = useMemo(() => cart?.items || [], [cart]);

  const selectedItems = useMemo(
    () => items.filter((item) => !deselectedIds.includes(item.variantId)),
    [items, deselectedIds]
  );

  const selectedVariantIds = useMemo(
    () => selectedItems.map((item) => item.variantId),
    [selectedItems]
  );

  const selectedQuantity = useMemo(
    () => selectedItems.reduce((sum, item) => sum + Number(item.quantity || 0), 0),
    [selectedItems]
  );

  const selectedSubtotal = useMemo(
    () => selectedItems.reduce((sum, item) => sum + Number(item.lineTotal || 0), 0),
    [selectedItems]
  );

  const allSelected = items.length > 0 && selectedItems.length === items.length;

  const toggleSelectAll = () => {
    if (allSelected) {
      setDeselectedIds(items.map((item) => item.variantId));
    } else {
      setDeselectedIds([]);
    }
  };

  const toggleSelectItem = (variantId) => {
    setDeselectedIds((prev) =>
      prev.includes(variantId) ? prev.filter((id) => id !== variantId) : [...prev, variantId]
    );
  };

  const handleRemoveSelected = async () => {
    if (selectedVariantIds.length === 0) return;
    if (allSelected) {
      await clearCart();
      setDeselectedIds([]);
      return;
    }
    setRemovingSelected(true);
    try {
      for (const variantId of selectedVariantIds) {
        await removeFromCart(variantId);
      }
    } finally {
      setRemovingSelected(false);
    }
  };

  const handleProceedToCheckout = () => {
    if (!isAuthenticated) {
      navigate('/login');
      return;
    }
    if (selectedVariantIds.length === 0) return;
    try {
      sessionStorage.setItem(CHECKOUT_SELECTED_STORAGE_KEY, JSON.stringify(selectedVariantIds));
    } catch {
      // Ignore storage quota errors
    }
    navigate('/checkout', { state: { selectedVariantIds } });
  };

  return (
    <MainLayout>
      <div className="container" style={{ padding: '36px 24px 72px', textAlign: 'left' }}>
        <div
          style={{
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'space-between',
            flexWrap: 'wrap',
            gap: '12px',
            marginBottom: '24px',
          }}
        >
          <h1 style={{ margin: 0, fontSize: '26px', fontWeight: 800 }}>
            Giỏ Hàng Của Bạn ({cart?.totalQuantity || 0})
          </h1>
          {items.length > 0 && (
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              {selectedVariantIds.length > 0 && !allSelected && (
                <button
                  type="button"
                  onClick={handleRemoveSelected}
                  disabled={removingSelected}
                  style={{
                    border: '1px solid #fed7aa',
                    background: '#fff7ed',
                    color: '#c2410c',
                    padding: '8px 14px',
                    borderRadius: '10px',
                    fontSize: '13px',
                    fontWeight: 600,
                  }}
                >
                  {removingSelected ? 'Đang xóa...' : `Xóa đã chọn (${selectedItems.length})`}
                </button>
              )}
              <button
                type="button"
                onClick={() => {
                  setDeselectedIds([]);
                  clearCart();
                }}
                style={{
                  border: '1px solid #fecaca',
                  background: '#fef2f2',
                  color: '#dc2626',
                  padding: '8px 14px',
                  borderRadius: '10px',
                  fontSize: '13px',
                  fontWeight: 600,
                }}
              >
                Xóa tất cả
              </button>
            </div>
          )}
        </div>

        {items.length === 0 ? (
          <div
            style={{
              textAlign: 'center',
              padding: '64px 24px',
              background: '#f8fafc',
              borderRadius: '18px',
              border: '1px solid #eef2f6',
            }}
          >
            <ShoppingBag size={44} color="#00875A" style={{ marginBottom: '12px' }} />
            <h2 style={{ margin: '0 0 8px', fontSize: '20px' }}>Giỏ hàng đang trống</h2>
            <p style={{ margin: '0 0 20px', color: '#64748b', fontSize: '14px' }}>
              Hãy chọn những món bánh kẹo lành mạnh yêu thích của bạn nhé!
            </p>
            <Link to="/products" className="view-all-btn">
              <span>Khám phá sản phẩm</span>
              <ArrowRight size={16} />
            </Link>
          </div>
        ) : (
          <div
            style={{
              display: 'grid',
              gridTemplateColumns: 'minmax(0, 1.5fr) minmax(290px, 0.8fr)',
              gap: '28px',
              alignItems: 'start',
            }}
          >
            <div style={{ display: 'flex', flexDirection: 'column', gap: '14px' }}>
              {/* Thanh chọn tất cả */}
              <div
                style={{
                  display: 'flex',
                  alignItems: 'center',
                  justifyContent: 'space-between',
                  padding: '12px 16px',
                  background: '#f8fafc',
                  border: '1px solid #eef2f6',
                  borderRadius: '12px',
                }}
              >
                <label
                  style={{
                    display: 'inline-flex',
                    alignItems: 'center',
                    gap: '10px',
                    cursor: 'pointer',
                    fontSize: '14px',
                    fontWeight: 700,
                    color: 'var(--navy)',
                  }}
                >
                  <input
                    type="checkbox"
                    checked={allSelected}
                    onChange={toggleSelectAll}
                    style={{ width: '17px', height: '17px', accentColor: 'var(--emerald)', cursor: 'pointer' }}
                  />
                  <span>
                    Chọn tất cả ({selectedItems.length}/{items.length} sản phẩm)
                  </span>
                </label>

                <span style={{ fontSize: '12.5px', color: 'var(--slate)' }}>
                  Chỉ những món được chọn sẽ được đặt hàng
                </span>
              </div>

              {items.map((item) => {
                const fallbackImg = getCategoryImage(item.categoryName);
                const isSelected = !deselectedIds.includes(item.variantId);
                return (
                  <div
                    key={item.variantId}
                    style={{
                      display: 'grid',
                      gridTemplateColumns: '24px 88px 1fr auto auto',
                      alignItems: 'center',
                      gap: '14px',
                      padding: '14px',
                      background: isSelected ? '#ffffff' : '#f8fafc',
                      border: `1.5px solid ${isSelected ? '#bbf7d0' : '#eef2f6'}`,
                      borderRadius: '14px',
                      opacity: isSelected ? 1 : 0.72,
                      transition: 'all 0.15s',
                    }}
                  >
                    <input
                      type="checkbox"
                      checked={isSelected}
                      onChange={() => toggleSelectItem(item.variantId)}
                      aria-label={`Chọn ${item.productName}`}
                      style={{ width: '17px', height: '17px', accentColor: 'var(--emerald)', cursor: 'pointer' }}
                    />

                    <Link to={`/products/${item.productSlug}`}>
                      <img
                        src={item.thumbnailUrl || fallbackImg}
                        alt={item.productName}
                        onError={(e) => {
                          if (e.currentTarget.src !== window.location.origin + fallbackImg) {
                            e.currentTarget.src = fallbackImg;
                          }
                        }}
                        style={{ width: '88px', height: '88px', objectFit: 'cover', borderRadius: '10px' }}
                      />
                    </Link>

                    <div>
                      <Link
                        to={`/products/${item.productSlug}`}
                        style={{ fontWeight: 700, fontSize: '15px', color: 'var(--navy)' }}
                      >
                        {item.productName}
                      </Link>
                      <div style={{ fontSize: '12.5px', color: '#64748b', marginTop: '4px' }}>
                        {item.variantName} ({item.weightGram}g) • {formatCurrency(item.unitPrice)}
                      </div>
                    </div>

                    <div className="qty-control">
                      <button
                        type="button"
                        onClick={() => updateQuantity(item.variantId, item.quantity - 1)}
                        aria-label="Giảm số lượng"
                      >
                        -
                      </button>
                      <span>{item.quantity}</span>
                      <button
                        type="button"
                        onClick={() =>
                          updateQuantity(
                            item.variantId,
                            Math.min(item.stockQuantity, item.quantity + 1)
                          )
                        }
                        aria-label="Tăng số lượng"
                      >
                        +
                      </button>
                    </div>

                    <div style={{ textAlign: 'right', display: 'flex', alignItems: 'center', gap: '14px' }}>
                      <strong style={{ fontSize: '15.5px', color: 'var(--emerald)' }}>
                        {formatCurrency(item.lineTotal)}
                      </strong>
                      <button
                        type="button"
                        onClick={() => removeFromCart(item.variantId)}
                        style={{ border: 'none', background: 'transparent', color: '#94a3b8' }}
                        aria-label="Xóa sản phẩm"
                      >
                        <Trash2 size={17} />
                      </button>
                    </div>
                  </div>
                );
              })}
            </div>

            <aside
              style={{
                background: '#ffffff',
                border: '1px solid #eef2f6',
                borderRadius: '16px',
                padding: '22px',
                position: 'sticky',
                top: '96px',
              }}
            >
              <h3 style={{ margin: '0 0 16px', fontSize: '18px', fontWeight: 800 }}>Tóm Tắt Đơn Hàng</h3>
              <div style={{ display: 'flex', justifyContent: 'space-between', marginBottom: '12px', fontSize: '14px' }}>
                <span style={{ color: '#64748b' }}>
                  Tạm tính ({selectedQuantity} món đã chọn)
                </span>
                <strong>{formatCurrency(selectedSubtotal)}</strong>
              </div>
              <div
                style={{
                  display: 'flex',
                  justifyContent: 'space-between',
                  marginBottom: '18px',
                  fontSize: '16px',
                  borderTop: '1px solid #f1f5f9',
                  paddingTop: '14px',
                }}
              >
                <strong>Tổng cộng</strong>
                <strong style={{ color: 'var(--emerald)', fontSize: '20px' }}>
                  {formatCurrency(selectedSubtotal)}
                </strong>
              </div>

              {selectedVariantIds.length === 0 && (
                <p style={{ margin: '0 0 12px', fontSize: '12.5px', color: '#dc2626', fontWeight: 600 }}>
                  Vui lòng tick chọn ít nhất 1 sản phẩm để đặt hàng.
                </p>
              )}

              <button
                type="button"
                className="auth-submit-btn"
                disabled={isAuthenticated && selectedVariantIds.length === 0}
                onClick={handleProceedToCheckout}
              >
                {isAuthenticated
                  ? `Tiến Hành Đặt Hàng (${selectedQuantity})`
                  : 'Đăng Nhập Để Đặt Hàng'}
              </button>
            </aside>
          </div>
        )}
      </div>
    </MainLayout>
  );
}

export default CartPage;
