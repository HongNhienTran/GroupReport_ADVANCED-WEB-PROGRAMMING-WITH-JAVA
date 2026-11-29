import { createContext, useContext, useEffect, useMemo, useRef, useState } from 'react';
import { wishlistApi } from '../api/wishlistApi';

const WishlistContext = createContext(null);

function errorMessage(error, fallback) {
  const status = error.response?.status;
  if (status === 401) return 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';
  if (status === 404) return 'Không tìm thấy sản phẩm hoặc hồ sơ tài khoản.';
  return fallback;
}

export function WishlistProvider({ isAuthenticated, children }) {
  const [products, setProducts] = useState([]);
  const [loading, setLoading] = useState(isAuthenticated);
  const [loadError, setLoadError] = useState('');
  const [expired, setExpired] = useState(false);
  const [loadAttempt, setLoadAttempt] = useState(0);
  const [notice, setNotice] = useState(null);
  const [pending, setPending] = useState(new Set());
  const requests = useRef(new Set());
  const favoriteIds = useMemo(() => new Set(products.map((product) => product.id)), [products]);

  useEffect(() => {
    if (!isAuthenticated) return;

    const controller = new AbortController();
    wishlistApi.list(controller.signal)
      .then(({ data }) => {
        if (!controller.signal.aborted) setProducts(data);
      })
      .catch((error) => {
        if (!controller.signal.aborted) {
          if (error.response?.status === 401) setExpired(true);
          setLoadError(errorMessage(error, 'Không tải được danh sách yêu thích. Vui lòng thử lại.'));
        }
      })
      .finally(() => {
        if (!controller.signal.aborted) setLoading(false);
      });

    return () => controller.abort();
  }, [isAuthenticated, loadAttempt]);

  useEffect(() => {
    if (!notice) return;
    const timer = setTimeout(() => setNotice(null), 4500);
    return () => clearTimeout(timer);
  }, [notice]);

  function retry() {
    setLoading(true);
    setLoadError('');
    setLoadAttempt((attempt) => attempt + 1);
  }

  function isFavorite(productId) {
    return favoriteIds.has(productId);
  }

  async function toggle(productId) {
    if (!isAuthenticated || expired || loading || loadError || requests.current.has(productId)) return;

    const removing = isFavorite(productId);
    requests.current.add(productId);
    setPending(new Set(requests.current));
    try {
      if (removing) {
        await wishlistApi.remove(productId);
        setProducts((current) => current.filter((product) => product.id !== productId));
      } else {
        const { data } = await wishlistApi.add(productId);
        setProducts((current) => [data, ...current.filter((product) => product.id !== productId)]);
      }
      setNotice({ message: removing ? 'Đã bỏ yêu thích.' : 'Đã thêm vào yêu thích.' });
    } catch (error) {
      if (error.response?.status === 401) setExpired(true);
      setNotice({ error: true, message: errorMessage(error, 'Không cập nhật được yêu thích. Vui lòng thử lại.') });
    } finally {
      requests.current.delete(productId);
      setPending(new Set(requests.current));
    }
  }

  return (
    <WishlistContext.Provider value={{ products: expired ? [] : products, isAuthenticated: isAuthenticated && !expired,
      expired, isFavorite, loading, loadError, pending, retry, toggle }}>
      {children}
      {notice && (
        <div className={`wishlist-notice${notice.error ? ' wishlist-notice-error' : ''}`} role={notice.error ? 'alert' : 'status'}>
          {notice.message}
        </div>
      )}
    </WishlistContext.Provider>
  );
}

export function useWishlist() {
  return useContext(WishlistContext);
}
