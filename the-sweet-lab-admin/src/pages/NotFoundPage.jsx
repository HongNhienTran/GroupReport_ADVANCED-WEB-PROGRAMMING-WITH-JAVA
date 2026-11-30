import { Link } from 'react-router-dom';
import AdminLayout from '../layouts/AdminLayout';

function NotFoundPage() {
  return (
    <AdminLayout title="Không tìm thấy trang">
      <div className="panel-card" style={{ padding: '56px 24px', textAlign: 'center' }}>
        <div style={{ fontSize: '56px', fontWeight: 800, color: 'var(--emerald)', lineHeight: 1 }}>
          404
        </div>
        <h2 style={{ margin: '12px 0 8px', fontSize: '20px', color: 'var(--navy)' }}>
          Trang quản trị không tồn tại
        </h2>
        <p style={{ margin: '0 0 20px', fontSize: '14px', color: 'var(--slate)' }}>
          Đường dẫn bạn truy cập không hợp lệ.
        </p>
        <Link to="/" className="btn-primary" style={{ display: 'inline-flex', textDecoration: 'none' }}>
          Về Tổng quan
        </Link>
      </div>
    </AdminLayout>
  );
}

export default NotFoundPage;
