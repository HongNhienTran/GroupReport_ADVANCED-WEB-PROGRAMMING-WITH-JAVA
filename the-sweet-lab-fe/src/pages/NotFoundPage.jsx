import { Link } from 'react-router-dom';
import MainLayout from '../layouts/MainLayout';

function NotFoundPage() {
  return (
    <MainLayout>
      <div
        className="container"
        style={{ padding: '72px 24px', textAlign: 'center', maxWidth: '560px' }}
      >
        <div style={{ fontSize: '64px', fontWeight: 800, color: 'var(--emerald)', lineHeight: 1 }}>
          404
        </div>
        <h1 style={{ margin: '12px 0 8px', fontSize: '24px', color: 'var(--navy)' }}>
          Không tìm thấy trang
        </h1>
        <p style={{ margin: '0 0 24px', fontSize: '14.5px', color: 'var(--slate)', lineHeight: 1.6 }}>
          Đường dẫn bạn truy cập không tồn tại hoặc đã được thay đổi.
        </p>
        <Link
          to="/"
          style={{
            display: 'inline-block',
            padding: '12px 24px',
            borderRadius: '12px',
            background: 'var(--emerald)',
            color: '#ffffff',
            fontWeight: 700,
            fontSize: '14px',
          }}
        >
          Quay về trang chủ
        </Link>
      </div>
    </MainLayout>
  );
}

export default NotFoundPage;
