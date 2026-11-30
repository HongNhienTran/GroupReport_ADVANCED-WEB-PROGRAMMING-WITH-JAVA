import { Link } from 'react-router-dom';
import { Award, RefreshCw, ShieldCheck, Truck } from 'lucide-react';

function Footer() {
  return (
    <>
      <div className="trust-strip">
        <div className="container trust-grid">
          <div className="trust-item">
            <div className="trust-icon">
              <Truck size={18} />
            </div>
            <div>
              <h4>GIAO SIÊU TỐC</h4>
              <p>Bảo quản lạnh, giao tận nơi</p>
            </div>
          </div>
          <div className="trust-item">
            <div className="trust-icon">
              <RefreshCw size={18} />
            </div>
            <div>
              <h4>ĐỔI TRẢ DỄ DÀNG</h4>
              <p>Trong 7 ngày nếu lỗi sản phẩm</p>
            </div>
          </div>
          <div className="trust-item">
            <div className="trust-icon">
              <Award size={18} />
            </div>
            <div>
              <h4>CHUẨN DINH DƯỠNG</h4>
              <p>Kiểm định calo &amp; hữu cơ</p>
            </div>
          </div>
          <div className="trust-item">
            <div className="trust-icon">
              <ShieldCheck size={18} />
            </div>
            <div>
              <h4>THANH TOÁN AN TOÀN</h4>
              <p>Bảo mật 100% đa phương thức</p>
            </div>
          </div>
        </div>
      </div>

      <footer className="site-footer">
        <div className="container">
          <div className="footer-grid">
            <div className="footer-col">
              <h5>VỀ CHÚNG TÔI</h5>
              <ul>
                <li><Link to="/about">Liên hệ nhà sáng lập</Link></li>
                <li><Link to="/products">Tất cả sản phẩm</Link></li>
                <li><Link to="/ai-tools">Công cụ AI dinh dưỡng</Link></li>
                <li><Link to="/#brands">Nhãn hàng đối tác</Link></li>
              </ul>
            </div>
            <div className="footer-col">
              <h5>CHÍNH SÁCH</h5>
              <ul>
                <li><Link to="/about">Chính sách đổi trả 7 ngày</Link></li>
                <li><Link to="/about">Chính sách bảo mật</Link></li>
                <li><Link to="/about">Điều khoản dịch vụ</Link></li>
                <li><Link to="/products">Cam kết chất lượng</Link></li>
              </ul>
            </div>
            <div className="footer-col">
              <h5>HỖ TRỢ MUA HÀNG</h5>
              <ul>
                <li><Link to="/cart">Giỏ hàng của bạn</Link></li>
                <li><Link to="/orders">Theo dõi đơn hàng</Link></li>
                <li><Link to="/profile">Tài khoản &amp; Hồ sơ</Link></li>
                <li><Link to="/ai-tools">Tư vấn dinh dưỡng AI</Link></li>
              </ul>
            </div>
            <div className="footer-col">
              <h5>LIÊN HỆ</h5>
              <ul>
                <li>Email: thesweetlab.contact@gmail.com</li>
                <li>Giờ hoạt động: 08:00 - 21:30 hàng ngày</li>
              </ul>
            </div>
          </div>

          <div className="footer-bottom">
            <div className="brand-logo" style={{ fontSize: '20px' }}>
              The Sweet<span>Lab.</span>
            </div>
            <div>Copyright &copy; 2026 The Sweet Lab. All rights reserved.</div>
          </div>
        </div>
      </footer>
    </>
  );
}

export default Footer;
