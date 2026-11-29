import { useEffect, useState } from 'react';
import { Lock, RefreshCw, Shield, Unlock } from 'lucide-react';
import { adminApi } from '../api/adminApi';
import AdminLayout from '../layouts/AdminLayout';

const STATUS_META = {
  ACTIVE: {
    label: 'Hoạt động',
    bg: 'var(--mint-bg)',
    color: 'var(--emerald)',
  },
  BLOCKED: {
    label: 'Đã khóa',
    bg: '#fef2f2',
    color: '#dc2626',
  },
  PENDING_VERIFICATION: {
    label: 'Chờ xác thực',
    bg: '#fffbeb',
    color: '#d97706',
  },
};

const ROLE_META = {
  ADMIN: {
    label: 'Quản trị viên',
    bg: '#eef2ff',
    color: '#4338ca',
  },
  CUSTOMER: {
    label: 'Khách hàng',
    bg: '#f1f5f9',
    color: '#475569',
  },
};

function formatDateTime(value) {
  if (!value) return '—';
  const date = new Date(value);
  if (Number.isNaN(date.getTime())) return '—';
  return new Intl.DateTimeFormat('vi-VN', {
    day: '2-digit',
    month: '2-digit',
    year: 'numeric',
    hour: '2-digit',
    minute: '2-digit',
  }).format(date);
}

function getInitials(name, email) {
  const source = (name || email || '?').trim();
  const parts = source.split(/\s+/);
  if (parts.length >= 2) {
    return `${parts[0][0]}${parts[parts.length - 1][0]}`.toUpperCase();
  }
  return source.slice(0, 2).toUpperCase();
}

/**
 * [PHÂN CÔNG: BẢO - Nhánh feat/bao-admin-report-users]
 * Nhiệm vụ: Trang Admin xem danh sách người dùng và khóa/mở khóa tài khoản.
 */
function UsersManagePage() {
  const [users, setUsers] = useState([]);
  const [pageInfo, setPageInfo] = useState({ page: 0, totalPages: 0, totalElements: 0 });
  const [keyword, setKeyword] = useState('');
  const [role, setRole] = useState('');
  const [status, setStatus] = useState('');
  const [page, setPage] = useState(0);
  const [loading, setLoading] = useState(true);
  const [updatingId, setUpdatingId] = useState(null);
  const [error, setError] = useState('');

  const loadUsers = async () => {
    setLoading(true);
    setError('');
    try {
      const params = { page, size: 10, sortBy: 'createdAt', sortDir: 'desc' };
      if (keyword.trim()) params.keyword = keyword.trim();
      if (role) params.role = role;
      if (status) params.status = status;

      const res = await adminApi.getUsers(params);
      const data = res.data || {};
      setUsers(data.content || []);
      setPageInfo({
        page: data.page ?? 0,
        totalPages: data.totalPages ?? 0,
        totalElements: data.totalElements ?? 0,
      });
    } catch (err) {
      setError(err.response?.data?.message || 'Không thể tải danh sách người dùng');
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    loadUsers();
  }, [page, keyword, role, status]);

  const handleToggleStatus = async (user) => {
    const isBlocked = user.status === 'BLOCKED';
    const nextStatus = isBlocked ? 'ACTIVE' : 'BLOCKED';
    const actionLabel = isBlocked ? 'mở khóa' : 'khóa';
    const displayName = user.fullName || user.email;

    if (!window.confirm(`Xác nhận ${actionLabel} tài khoản "${displayName}" (${user.email})?`)) {
      return;
    }

    setUpdatingId(user.accountId);
    setError('');
    try {
      await adminApi.updateUserStatus(user.accountId, nextStatus);
      await loadUsers();
    } catch (err) {
      setError(err.response?.data?.message || `Không thể ${actionLabel} tài khoản`);
    } finally {
      setUpdatingId(null);
    }
  };

  return (
    <AdminLayout title="Quản lý người dùng">
      {error && <div className="error-banner">{error}</div>}

      <div className="panel-card">
        <div className="panel-header">
          <h2>Danh sách tài khoản ({pageInfo.totalElements})</h2>
          <div className="toolbar-group">
            <input
              type="text"
              className="search-input"
              placeholder="Tìm email, SĐT, họ tên..."
              value={keyword}
              onChange={(e) => {
                setKeyword(e.target.value);
                setPage(0);
              }}
            />
            <select
              className="select-input"
              value={role}
              onChange={(e) => {
                setRole(e.target.value);
                setPage(0);
              }}
            >
              <option value="">Tất cả vai trò</option>
              <option value="CUSTOMER">Khách hàng (CUSTOMER)</option>
              <option value="ADMIN">Quản trị viên (ADMIN)</option>
            </select>
            <select
              className="select-input"
              value={status}
              onChange={(e) => {
                setStatus(e.target.value);
                setPage(0);
              }}
            >
              <option value="">Tất cả trạng thái</option>
              <option value="ACTIVE">Hoạt động (ACTIVE)</option>
              <option value="BLOCKED">Đã khóa (BLOCKED)</option>
              <option value="PENDING_VERIFICATION">Chờ xác thực</option>
            </select>
            <button
              type="button"
              className="btn-secondary"
              onClick={loadUsers}
              disabled={loading}
              title="Làm mới danh sách"
            >
              <RefreshCw size={15} />
              <span>Làm mới</span>
            </button>
          </div>
        </div>

        {loading ? (
          <div style={{ padding: '36px', textAlign: 'center', color: 'var(--slate)' }}>
            Đang tải dữ liệu...
          </div>
        ) : users.length === 0 ? (
          <div style={{ padding: '42px', textAlign: 'center', color: 'var(--slate)' }}>
            Không tìm thấy tài khoản nào phù hợp với bộ lọc.
          </div>
        ) : (
          <table className="data-table">
            <thead>
              <tr>
                <th>ID</th>
                <th>Người dùng</th>
                <th>Số điện thoại</th>
                <th>Vai trò</th>
                <th>Trạng thái</th>
                <th>Ngày tạo</th>
                <th>Đăng nhập cuối</th>
                <th style={{ textAlign: 'right' }}>Thao tác</th>
              </tr>
            </thead>
            <tbody>
              {users.map((u) => {
                const statusInfo = STATUS_META[u.status] || {
                  label: u.status,
                  bg: '#f1f5f9',
                  color: '#475569',
                };
                const roleInfo = ROLE_META[u.role] || {
                  label: u.role,
                  bg: '#f1f5f9',
                  color: '#475569',
                };
                const isAdmin = u.role === 'ADMIN';
                const isBlocked = u.status === 'BLOCKED';

                return (
                  <tr key={u.accountId}>
                    <td style={{ color: 'var(--slate)', fontWeight: 600 }}>#{u.accountId}</td>
                    <td>
                      <div style={{ display: 'flex', alignItems: 'center', gap: '12px' }}>
                        <div
                          style={{
                            width: '38px',
                            height: '38px',
                            borderRadius: '999px',
                            background: isAdmin ? '#eef2ff' : 'var(--mint-bg)',
                            color: isAdmin ? '#4338ca' : 'var(--emerald)',
                            display: 'flex',
                            alignItems: 'center',
                            justifyContent: 'center',
                            fontWeight: 700,
                            fontSize: '13px',
                            flexShrink: 0,
                          }}
                        >
                          {getInitials(u.fullName, u.email)}
                        </div>
                        <div>
                          <div style={{ fontWeight: 700 }}>{u.fullName || 'Chưa cập nhật'}</div>
                          <div style={{ fontSize: '12px', color: 'var(--slate)' }}>{u.email}</div>
                        </div>
                      </div>
                    </td>
                    <td>{u.phone || '—'}</td>
                    <td>
                      <span
                        className="status-pill"
                        style={{ background: roleInfo.bg, color: roleInfo.color }}
                      >
                        {roleInfo.label}
                      </span>
                    </td>
                    <td>
                      <span
                        className="status-pill"
                        style={{ background: statusInfo.bg, color: statusInfo.color }}
                      >
                        {statusInfo.label}
                      </span>
                    </td>
                    <td style={{ fontSize: '12.5px', color: 'var(--slate)' }}>
                      {formatDateTime(u.createdAt)}
                    </td>
                    <td style={{ fontSize: '12.5px', color: 'var(--slate)' }}>
                      {formatDateTime(u.lastLoginAt)}
                    </td>
                    <td style={{ textAlign: 'right' }}>
                      {isAdmin ? (
                        <span
                          title="Không thể khóa tài khoản Quản trị viên"
                          style={{
                            display: 'inline-flex',
                            alignItems: 'center',
                            gap: '5px',
                            fontSize: '12px',
                            fontWeight: 600,
                            color: 'var(--slate)',
                            padding: '5px 10px',
                            borderRadius: '8px',
                            background: '#f8fafc',
                            border: '1px solid var(--border)',
                          }}
                        >
                          <Shield size={14} />
                          <span>Được bảo vệ</span>
                        </span>
                      ) : (
                        <button
                          type="button"
                          className={isBlocked ? 'btn-secondary' : 'btn-secondary'}
                          disabled={updatingId === u.accountId}
                          onClick={() => handleToggleStatus(u)}
                          style={
                            isBlocked
                              ? {
                                  borderColor: '#bbf7d0',
                                  color: 'var(--emerald)',
                                  background: 'var(--mint-soft)',
                                  padding: '6px 12px',
                                  fontSize: '12.5px',
                                }
                              : {
                                  borderColor: '#fecaca',
                                  color: '#dc2626',
                                  background: '#fef2f2',
                                  padding: '6px 12px',
                                  fontSize: '12.5px',
                                }
                          }
                        >
                          {isBlocked ? <Unlock size={14} /> : <Lock size={14} />}
                          <span>
                            {updatingId === u.accountId
                              ? 'Đang xử lý...'
                              : isBlocked
                              ? 'Mở khóa'
                              : 'Khóa'}
                          </span>
                        </button>
                      )}
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        )}

        {pageInfo.totalPages > 1 && (
          <div
            style={{
              padding: '14px 20px',
              display: 'flex',
              justifyContent: 'flex-end',
              gap: '8px',
              borderTop: '1px solid var(--border)',
            }}
          >
            <button
              type="button"
              className="btn-secondary"
              disabled={page === 0}
              onClick={() => setPage((p) => Math.max(0, p - 1))}
            >
              Trước
            </button>
            <span style={{ alignSelf: 'center', fontSize: '13px', fontWeight: 600 }}>
              Trang {pageInfo.page + 1} / {pageInfo.totalPages}
            </span>
            <button
              type="button"
              className="btn-secondary"
              disabled={page >= pageInfo.totalPages - 1}
              onClick={() => setPage((p) => p + 1)}
            >
              Sau
            </button>
          </div>
        )}
      </div>
    </AdminLayout>
  );
}

export default UsersManagePage;
