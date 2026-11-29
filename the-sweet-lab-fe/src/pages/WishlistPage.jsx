import { Link } from 'react-router-dom';
import ProductCard from '../components/common/ProductCard';
import { useWishlist } from '../context/WishlistContext';
import MainLayout from '../layouts/MainLayout';

/**
 * [PHÂN CÔNG: QUÂN - Nhánh feat/quan-flashsale-voucher-wishlist]
 * Nhiệm vụ: Trang hiển thị và quản lý danh sách sản phẩm yêu thích của người dùng.
 */
function WishlistPage() {
  const { products, isAuthenticated, expired, loading, loadError, retry } = useWishlist();

  return (
    <MainLayout>
      <div className="container wishlist-page">
        <h1>Sản Phẩm Yêu Thích</h1>
        {!isAuthenticated ? (
          <div className="wishlist-empty">
            <p>{expired ? 'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.' : 'Đăng nhập để xem và lưu sản phẩm yêu thích của bạn.'}</p>
            <Link to="/login" className="view-all-btn">Đăng nhập</Link>
          </div>
        ) : loading ? (
          <p className="wishlist-empty" role="status">Đang tải danh sách yêu thích…</p>
        ) : loadError ? (
          <div className="wishlist-empty">
            <p role="alert">{loadError}</p>
            <button type="button" className="view-all-btn" onClick={retry}>Thử lại</button>
          </div>
        ) : products.length === 0 ? (
          <div className="wishlist-empty">
            <p>Bạn chưa lưu sản phẩm yêu thích nào.</p>
            <Link to="/products" className="view-all-btn">Xem sản phẩm</Link>
          </div>
        ) : (
          <div className="product-grid-4">
            {products.map((product) => <ProductCard key={product.id} product={product} />)}
          </div>
        )}
      </div>
    </MainLayout>
  );
}

export default WishlistPage;
