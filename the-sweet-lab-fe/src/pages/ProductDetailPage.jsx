import { useCallback, useEffect, useState } from 'react';
import { Link, useParams, useSearchParams } from 'react-router-dom';
import { ArrowRight, ChevronRight, ShieldAlert, ShoppingCart, Star } from 'lucide-react';
import { aiApi } from '../api/aiApi';
import { catalogApi } from '../api/catalogApi';
import { profileApi } from '../api/profileApi';
import { useAuth } from '../context/AuthContext';
import { useCart } from '../context/CartContext';
import ProductCard from '../components/common/ProductCard';
import WishlistButton from '../components/common/WishlistButton';
import NutritionFactsTable from '../components/product-detail/NutritionFactsTable';
import ProductGallery from '../components/product-detail/ProductGallery';
import ProductReviewsSection from '../components/product-detail/ProductReviewsSection';
import MainLayout from '../layouts/MainLayout';
import { formatAllergenList, formatCurrency } from '../utils/format';
import { useActiveFlashSales } from '../hooks/useActiveFlashSales';
import { findVariantOffer, flashDiscountPercent } from '../utils/flashSalePricing';

function ProductDetailPage() {
  const { slug } = useParams();
  const [params, setParams] = useSearchParams();
  const { live, sales, error: saleError, retry } = useActiveFlashSales();
  const { isAuthenticated, user } = useAuth();
  const { addToCart } = useCart();

  const [product, setProduct] = useState(null);
  const [userAllergens, setUserAllergens] = useState([]);
  const [quantity, setQuantity] = useState(1);
  const [addedMsg, setAddedMsg] = useState('');
  const [adding, setAdding] = useState(false);
  const [relatedProducts, setRelatedProducts] = useState([]);
  const [recommendedProducts, setRecommendedProducts] = useState([]);
  const [loading, setLoading] = useState(true);

  const updateReviewSummary = useCallback((productId, averageRating, reviewCount) => {
    setProduct((current) => {
      if (current?.id !== productId ||
          (current.averageRating === averageRating && current.reviewCount === reviewCount)) return current;
      return { ...current, averageRating, reviewCount };
    });
  }, []);

  useEffect(() => {
    let current = true;
    const loadDetail = async () => {
      setLoading(true);
      setQuantity(1);
      setAddedMsg('');
      try {
        const res = await catalogApi.getProductBySlug(slug);
        if (!current) return;
        const detail = res.data;
        setProduct(detail);

        if (detail?.id) {
          aiApi.trackEvent({ productId: detail.id, actionType: 'VIEW' });
        }

        const [relRes, recRes] = await Promise.allSettled([
          detail?.category?.id
            ? catalogApi.getProducts({
                categoryId: detail.category.id,
                page: 0,
                size: 9,
                sortBy: 'id',
                sortDir: 'asc',
              })
            : Promise.resolve({ data: { content: [] } }),
          aiApi.getRecommendations({ limit: 9 }),
        ]);

        if (!current) return;
        if (relRes.status === 'fulfilled') {
          const items = (relRes.value.data?.content || [])
            .filter((item) => item.id !== detail.id)
            .slice(0, 8);
          setRelatedProducts(items);
        }

        if (recRes.status === 'fulfilled') {
          const recItems = (recRes.value.data || [])
            .filter((item) => item.id !== detail.id)
            .slice(0, 8);
          setRecommendedProducts(recItems);
        }

      } catch (err) {
        if (!current) return;
        console.error('Failed to load product detail:', err);
        setProduct(null);
      } finally {
        if (current) setLoading(false);
      }
    };

    loadDetail();
    window.scrollTo({ top: 0, behavior: 'smooth' });
    return () => { current = false; };
  }, [slug]);

  useEffect(() => {
    if (!isAuthenticated || user?.role !== 'CUSTOMER') {
      setUserAllergens([]);
      return;
    }
    let active = true;
    profileApi
      .getProfile()
      .then((res) => {
        if (!active) return;
        setUserAllergens(res?.data?.nutritionProfile?.allergens || []);
      })
      .catch(() => {
        if (active) setUserAllergens([]);
      });
    return () => {
      active = false;
    };
  }, [isAuthenticated, user?.role]);

  if (loading) {
    return (
      <MainLayout>
        <div className="container" style={{ padding: '80px 24px', textAlign: 'center', color: '#64748b' }}>
          Đang tải thông tin sản phẩm...
        </div>
      </MainLayout>
    );
  }

  if (!product) {
    return (
      <MainLayout>
        <div className="container" style={{ padding: '80px 24px', textAlign: 'center' }}>
          <h2>Không tìm thấy sản phẩm</h2>
          <Link to="/products" className="view-all-btn" style={{ marginTop: '12px' }}>
            Quay lại danh sách sản phẩm
          </Link>
        </div>
      </MainLayout>
    );
  }

  const selectedVariant = product.variants?.find((variant) => String(variant.id) === params.get('variantId'))
    ?? product.variants?.[0];
  const offer = findVariantOffer(live, product.id, selectedVariant?.id);
  const activePrice = offer?.flashSalePrice ?? selectedVariant?.price ?? 0;
  const activeOriginal = offer?.regularPrice ?? selectedVariant?.originalPrice;
  const available = offer?.remaining ?? selectedVariant?.stockQuantity ?? 0;
  const purchaseQuantity = Math.min(quantity, available);
  const fromSale = params.has('saleId');
  const checkingPrice = fromSale && sales === null && !saleError;

  function selectVariant(variant) {
    const next = new URLSearchParams(params);
    next.set('variantId', variant.id);
    next.delete('saleId');
    setParams(next, { replace: true, preventScrollReset: true });
    setQuantity(1);
    setAddedMsg('');
  }

  async function addSelectedVariant() {
    setAdding(true);
    try {
      const cart = await addToCart({ variantId: selectedVariant.id, saleId: offer?.saleId, quantity: purchaseQuantity });
      const line = cart.items.find((item) => item.variantId === selectedVariant.id);
      setAddedMsg(line && Number(line.unitPrice) !== Number(activePrice)
        ? `Đã thêm vào giỏ. Giá hiện tại là ${formatCurrency(line.unitPrice)}.`
        : 'Đã thêm vào giỏ hàng!');
    } catch (err) {
      setAddedMsg(err.response?.data?.message || 'Không thể thêm vào giỏ hàng.');
    } finally {
      setAdding(false);
    }
  }

  return (
    <MainLayout>
      <div className="container detail-page-wrap">
        <nav className="breadcrumb-bar" aria-label="Breadcrumb">
          <Link to="/">Trang chủ</Link>
          <ChevronRight size={14} />
          <Link to={`/products?categoryId=${product.category?.id || ''}`}>
            {product.category?.name}
          </Link>
          <ChevronRight size={14} />
          <span style={{ color: 'var(--navy)', fontWeight: 600 }}>{product.name}</span>
        </nav>

        <div className="detail-main-grid">
          <ProductGallery
            images={product.images}
            productName={product.name}
            categoryName={product.category?.name}
          />

          <div>
            <div className="detail-badges">
              <span className="detail-brand-pill">{product.brand?.name}</span>
              <span className="detail-cat-pill">{product.category?.name}</span>
              {product.nutritionTags?.map((tag) => (
                <span key={tag.id} className="detail-cat-pill">
                  #{tag.name}
                </span>
              ))}
            </div>

            <h1 className="detail-title">{product.name}</h1>

            {(() => {
              const matchedAllergens = (product.allergens || []).filter((alg) =>
                userAllergens.includes(alg)
              );
              if (matchedAllergens.length === 0) return null;
              return (
                <div
                  role="alert"
                  style={{
                    display: 'flex',
                    alignItems: 'center',
                    gap: '10px',
                    padding: '10px 14px',
                    borderRadius: '12px',
                    background: '#fef2f2',
                    border: '1px solid #fecaca',
                    color: '#b91c1c',
                    fontSize: '13.5px',
                    fontWeight: 600,
                    marginBottom: '12px',
                  }}
                >
                  <ShieldAlert size={18} style={{ flexShrink: 0 }} />
                  <span>
                    Cảnh báo dị ứng: Sản phẩm chứa thành phần thuộc hồ sơ dị ứng của bạn (
                    {formatAllergenList(matchedAllergens)}).
                  </span>
                </div>
              );
            })()}

            <div style={{ display: 'inline-flex', alignItems: 'center', gap: '6px', marginBottom: '12px', fontSize: '13.5px', fontWeight: 700, color: 'var(--navy)' }}>
              <Star size={15} fill="#FACC15" color="#FACC15" />
              <span>{product.reviewCount > 0 ? product.averageRating.toFixed(1) : '0.0'}</span>
              <span style={{ color: 'var(--slate)', fontWeight: 500 }}>({product.reviewCount ?? 0} đánh giá)</span>
            </div>

            <div className="detail-price-row">
              <span className="detail-price">{checkingPrice ? 'Đang kiểm tra giá…' : formatCurrency(activePrice)}</span>
              {!checkingPrice && activeOriginal > activePrice && (
                <span className="detail-original-price">{formatCurrency(activeOriginal)}</span>
              )}
              {offer && <span className="detail-cat-pill">Flash Sale −{flashDiscountPercent(offer)}% · Còn {offer.remaining} suất</span>}
            </div>
            {saleError && <p role="alert">Chưa xác minh được giá Flash Sale. <button type="button" onClick={retry}>Thử lại</button></p>}
            {fromSale && !offer && !saleError && !checkingPrice &&
              <p role="status">Ưu đãi đã hết suất hoặc không còn hiệu lực. Giá hiển thị là giá bán hiện tại.</p>}

            {product.variants && product.variants.length > 0 && (
              <div>
                <p className="detail-section-label">
                  Quy cách / Biến thể ({selectedVariant?.weightGram}g • Còn{' '}
                  {selectedVariant?.stockQuantity} sản phẩm)
                </p>
                <div className="variant-list">
                  {product.variants.map((variant) => (
                    <button
                      key={variant.id}
                      type="button"
                      className={`variant-btn ${selectedVariant?.id === variant.id ? 'active' : ''}`}
                      onClick={() => selectVariant(variant)}
                    >
                      {variant.name}
                    </button>
                  ))}
                </div>
              </div>
            )}

            <div className="detail-qty-actions">
              <div className="qty-control">
                <button
                  type="button"
                  onClick={() => setQuantity(Math.max(1, purchaseQuantity - 1))}
                  aria-label="Giảm số lượng"
                >
                  -
                </button>
                <span>{purchaseQuantity}</span>
                <button
                  type="button"
                  onClick={() => setQuantity(Math.min(available, purchaseQuantity + 1))}
                  aria-label="Tăng số lượng"
                >
                  +
                </button>
              </div>

              <button
                type="button"
                className="detail-add-btn"
                disabled={adding || purchaseQuantity < 1 || checkingPrice || (fromSale && saleError)}
                onClick={addSelectedVariant}
              >
                <ShoppingCart size={18} />
                <span>{adding ? 'Đang thêm…' : 'Thêm vào giỏ hàng'}</span>
              </button>

              <WishlistButton productId={product.id} detail />
            </div>
            {addedMsg && <p role="status">{addedMsg}</p>}

            <div className="detail-info-card">
              <div>
                <strong>Mô tả:</strong> {product.description}
              </div>
              <div>
                <strong>Thành phần:</strong> {product.ingredients}
              </div>
              <div>
                <strong>Hạn sử dụng:</strong> {product.shelfLifeDays} ngày •{' '}
                <strong>Bảo quản:</strong> {product.storageInstruction}
              </div>
              {product.allergens && product.allergens.length > 0 && (
                <div style={{ display: 'flex', alignItems: 'center', gap: '6px', color: '#b45309' }}>
                  <ShieldAlert size={16} />
                  <span>
                    <strong>Lưu ý dị ứng:</strong> Sản phẩm có chứa {formatAllergenList(product.allergens)}.
                  </span>
                </div>
              )}
            </div>
          </div>
        </div>

        <NutritionFactsTable nutritionFacts={product.nutritionFacts} />

        <ProductReviewsSection
          key={product.id}
          productId={product.id}
          averageRating={product.averageRating}
          reviewCount={product.reviewCount}
          onSummaryChange={updateReviewSummary}
        />

        {relatedProducts.length > 0 && (
          <section className="related-section">
            <div className="related-header">
              <h2>Sản Phẩm Liên Quan</h2>
              <Link
                to={`/products?categoryId=${product.category?.id || ''}`}
                className="view-all-btn"
              >
                <span>Xem thêm</span>
                <ArrowRight size={15} />
              </Link>
            </div>
            <div className="product-grid-4">
              {relatedProducts.map((item) => (
                <ProductCard key={item.id} product={item} />
              ))}
            </div>
          </section>
        )}

        {recommendedProducts.length > 0 && (
          <section className="related-section">
            <div className="related-header">
              <h2>Gợi Ý Dành Riêng Cho Bạn</h2>
              <Link to="/products" className="view-all-btn">
                <span>Tất cả sản phẩm</span>
                <ArrowRight size={15} />
              </Link>
            </div>
            <div className="product-grid-4">
              {recommendedProducts.map((item) => (
                <ProductCard key={item.id} product={item} />
              ))}
            </div>
          </section>
        )}
      </div>
    </MainLayout>
  );
}

export default ProductDetailPage;
