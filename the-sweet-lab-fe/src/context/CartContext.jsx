import { createContext, useCallback, useContext, useEffect, useRef, useState } from 'react';
import { cartApi } from '../api/cartApi';
import { useAuth } from './AuthContext';
import { formatCurrency } from '../utils/format';

const CartContext = createContext(null);

export function CartProvider({ children }) {
  const { isAuthenticated, user } = useAuth();
  return <CartSession key={isAuthenticated ? user.accountId ?? user.email : 'guest'} isAuthenticated={isAuthenticated}>
    {children}
  </CartSession>;
}

function CartSession({ children, isAuthenticated }) {
  const [cart, setCart] = useState({ totalQuantity: 0, subtotal: 0, items: [] });
  const [notice, setNotice] = useState('');
  const lastPrices = useRef(null);
  const revision = useRef(0);
  const initialMerge = useRef(null);

  const applyCart = useCallback((next) => {
    revision.current++;
    const key = `flash-sale-cart-prices:${next.cartId}`;
    let previous = lastPrices.current?.key === key ? lastPrices.current.prices : null;
    if (!previous) {
      try { previous = JSON.parse(sessionStorage.getItem(key)); } catch { /* Storage may be unavailable. */ }
    }
    const changes = next.items.filter((item) => previous?.[item.variantId] != null &&
      previous[item.variantId] !== item.unitPrice);
    if (changes.length) {
      const lines = changes.map((item) =>
        `${item.productName} (${item.variantName}): ${formatCurrency(previous[item.variantId])} → ${formatCurrency(item.unitPrice)}`);
      setNotice(`Giá trong giỏ đã cập nhật. ${lines.join('; ')}. Khi Flash Sale hết hạn, bị vô hiệu hóa hoặc không đủ suất cho số lượng trong giỏ, cả dòng dùng giá bán thường.`);
    }
    const prices = Object.fromEntries(next.items.map((item) => [item.variantId, item.unitPrice]));
    lastPrices.current = { key, prices };
    try { sessionStorage.setItem(key, JSON.stringify(prices)); } catch { /* In-memory comparison still works. */ }
    setCart(next);
  }, []);

  const refreshCart = useCallback(async (signal) => {
    const version = revision.current;
    try {
      const res = await cartApi.getCart(signal);
      if (!signal?.aborted && revision.current === version) applyCart(res.data);
    } catch {
      if (!signal?.aborted && Object.keys(lastPrices.current?.prices ?? {}).length)
        setNotice('Chưa thể cập nhật giá giỏ hàng. Vui lòng kiểm tra kết nối và tải lại trang.');
    }
  }, [applyCart]);

  useEffect(() => {
    const controller = new AbortController();
    const syncCart = async () => {
      if (isAuthenticated) {
        try {
          const version = revision.current;
          initialMerge.current ??= cartApi.mergeGuestCart();
          const res = await initialMerge.current;
          if (!controller.signal.aborted) {
            if (revision.current === version) applyCart(res.data);
            else await refreshCart(controller.signal);
          }
          return;
        } catch {
          // Fall back to fetching user cart
        }
      }
      if (!controller.signal.aborted) await refreshCart(controller.signal);
    };
    syncCart();
    return () => controller.abort();
  }, [isAuthenticated, refreshCart, applyCart]);

  const hasItems = cart.items.length > 0;
  useEffect(() => {
    if (!hasItems) return;
    const controller = new AbortController();
    const refreshVisible = () => { if (!document.hidden) refreshCart(controller.signal); };
    const poll = setInterval(refreshVisible, 30000);
    document.addEventListener('visibilitychange', refreshVisible);
    window.addEventListener('focus', refreshVisible);
    return () => {
      controller.abort();
      clearInterval(poll);
      document.removeEventListener('visibilitychange', refreshVisible);
      window.removeEventListener('focus', refreshVisible);
    };
  }, [hasItems, refreshCart]);

  const addToCart = async ({ productId = null, variantId = null, saleId, quantity = 1 }) => {
    const res = await cartApi.addItem({ productId, variantId, saleId, quantity });
    applyCart(res.data);
    return res.data;
  };

  const updateQuantity = async (variantId, quantity) => {
    try {
      const res = await cartApi.updateItem(variantId, quantity);
      applyCart(res.data);
      return res.data;
    } catch (err) {
      setNotice(err.response?.data?.message || 'Không thể cập nhật số lượng trong giỏ.');
      await refreshCart();
    }
  };

  const removeFromCart = async (variantId) => {
    const res = await cartApi.removeItem(variantId);
    applyCart(res.data);
    return res.data;
  };

  const clearCart = async () => {
    const res = await cartApi.clearCart();
    applyCart(res.data);
    return res.data;
  };

  return (
    <CartContext.Provider
      value={{
        cart,
        totalQuantity: cart?.totalQuantity || 0,
        addToCart,
        updateQuantity,
        removeFromCart,
        clearCart,
        refreshCart,
      }}
    >
      {children}
      {notice && <aside className="wishlist-notice" role="status">{notice}{' '}
        <button type="button" onClick={() => setNotice('')}>Đóng</button>
      </aside>}
    </CartContext.Provider>
  );
}

export function useCart() {
  const ctx = useContext(CartContext);
  if (!ctx) {
    throw new Error('useCart must be used within CartProvider');
  }
  return ctx;
}
