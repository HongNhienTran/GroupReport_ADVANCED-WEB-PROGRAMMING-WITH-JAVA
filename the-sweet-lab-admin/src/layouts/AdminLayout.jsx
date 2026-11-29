import { useState } from 'react';
import { NavLink, useNavigate } from 'react-router-dom';
import {
  Award,
  FolderTree,
  LayoutDashboard,
  LogOut,
  Package,
  PanelLeftClose,
  PanelLeftOpen,
  ShoppingBag,
  Users,
  ShoppingCart,
  MessageSquare,
  Ticket,
  Zap,
} from 'lucide-react';
import { useAdminAuth } from '../context/AdminAuthContext';

function AdminLayout({ title, children }) {
  const { user, logout } = useAdminAuth();
  const navigate = useNavigate();
  const [collapsed, setCollapsed] = useState(
    () => localStorage.getItem('adminSidebarCollapsed') === 'true'
  );

  const initial = user?.fullName
    ? user.fullName.trim().charAt(0).toUpperCase()
    : 'A';

  const toggleSidebar = () => {
    setCollapsed((prev) => {
      const next = !prev;
      localStorage.setItem('adminSidebarCollapsed', String(next));
      return next;
    });
  };

  const handleLogout = async () => {
    await logout();
    navigate('/login');
  };

  return (
    <div className={`admin-shell ${collapsed ? 'collapsed' : ''}`}>
      <aside className="admin-sidebar">
        <div className="admin-brand-row">
          <div className="admin-brand">
            <div className="admin-brand-logo">
              The Sweet<span>Lab.</span>
            </div>
            <div className="admin-brand-sub">ADMIN PORTAL</div>
          </div>

          <button
            type="button"
            className="sidebar-toggle-btn"
            onClick={toggleSidebar}
            title={collapsed ? 'Mở rộng thanh bên' : 'Thu gọn thanh bên'}
            aria-label="Thu gọn/Mở rộng sidebar"
          >
            {collapsed ? (
              <PanelLeftOpen size={17} />
            ) : (
              <PanelLeftClose size={17} />
            )}
          </button>
        </div>

        <nav className="admin-nav">
          <NavLink
            to="/"
            end
            title="Tổng quan"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <LayoutDashboard size={18} />
            <span>Tổng quan</span>
          </NavLink>

          <NavLink
            to="/products"
            title="Sản phẩm"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <Package size={18} />
            <span>Sản phẩm</span>
          </NavLink>

          <NavLink
            to="/categories"
            title="Danh mục"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <FolderTree size={18} />
            <span>Danh mục</span>
          </NavLink>

          <NavLink
            to="/brands"
            title="Nhãn hàng"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <Award size={18} />
            <span>Nhãn hàng</span>
          </NavLink>

          <NavLink
            to="/orders"
            title="Đơn hàng"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <ShoppingBag size={18} />
            <span>Đơn hàng</span>
          </NavLink>
          <NavLink
            to="/users"
            title="Người dùng"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <Users size={18} />
            <span>Người dùng</span>
          </NavLink>

          <NavLink
            to="/orders"
            title="Đơn hàng"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <ShoppingCart size={18} />
            <span>Đơn hàng</span>
          </NavLink>

          <NavLink
            to="/vouchers"
            title="Voucher"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <Ticket size={18} />
            <span>Voucher</span>
          </NavLink>

          <NavLink
            to="/flash-sales"
            title="Flash Sale"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <Zap size={18} />
            <span>Flash Sale</span>
          </NavLink>

          <NavLink
            to="/reviews"
            title="Quản lý đánh giá"
            className={({ isActive }) => `admin-nav-link ${isActive ? 'active' : ''}`}
          >
            <MessageSquare size={18} />
            <span>Quản lý đánh giá</span>
          </NavLink>
        </nav>
      </aside>

      <div className="admin-main">
        <header className="admin-topbar">
          <div className="admin-topbar-title">{title}</div>

          <div className="admin-user-bar">
            <div className="admin-user-chip">
              <span className="admin-avatar">{initial}</span>
              <span>{user?.fullName || 'Administrator'}</span>
            </div>

            <button
              type="button"
              className="btn-logout"
              onClick={handleLogout}
            >
              <LogOut size={15} />
              <span>Đăng xuất</span>
            </button>
          </div>
        </header>

        <main className="admin-content">{children}</main>
      </div>
    </div>
  );
}

export default AdminLayout;