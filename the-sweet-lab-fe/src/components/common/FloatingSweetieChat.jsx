import { useEffect, useRef, useState } from 'react';
import { Link } from 'react-router-dom';
import { ExternalLink, LogIn, Maximize2, MessageCircle, Minus, Send, Sparkles, X } from 'lucide-react';
import { aiApi } from '../../api/aiApi';
import { useAuth } from '../../context/AuthContext';
import { formatCurrency } from '../../utils/format';

const QUICK_OPTIONS = [
  {
    label: 'Gợi ý theo hồ sơ dinh dưỡng',
    prompt: 'Gợi ý cho mình 3 sản phẩm phù hợp nhất theo hồ sơ dinh dưỡng và dị ứng của mình nhé.',
    primary: true,
  },
];

function sanitizeChatText(raw) {
  if (!raw) return '';
  return raw
    .split('\n')
    .filter((line) => !/^\s*\|?(\s*:?-{2,}:?\s*\|)+\s*$/.test(line))
    .map((line) => {
      let next = line;
      const trimmed = next.trim();
      if (trimmed.startsWith('|') && trimmed.endsWith('|')) {
        next = trimmed
          .slice(1, -1)
          .split('|')
          .map((cell) => cell.trim())
          .filter(Boolean)
          .join(' • ');
      }
      next = next.replace(/\[([^\]]+)\]\(\/products\/[a-zA-Z0-9_-]+\)/g, '**$1**');
      next = next.replace(/\s*\(?\/products\/[a-zA-Z0-9_-]+\)?/g, '');
      return next.replace(/^#{1,4}\s+/, '');
    })
    .join('\n')
    .trim();
}

function renderFormattedLine(text) {
  const tokenRegex = /(\*\*[^*]+\*\*)/g;
  const parts = [];
  let lastIndex = 0;
  let match;
  let key = 0;

  while ((match = tokenRegex.exec(text)) !== null) {
    if (match.index > lastIndex) {
      parts.push(text.slice(lastIndex, match.index));
    }
    const token = match[0];
    if (token.startsWith('**') && token.endsWith('**')) {
      parts.push(<strong key={`bld-${key++}`}>{token.slice(2, -2)}</strong>);
    }
    lastIndex = tokenRegex.lastIndex;
  }

  if (lastIndex < text.length) {
    parts.push(text.slice(lastIndex));
  }
  return parts;
}

function renderMessageContent(content) {
  const cleaned = sanitizeChatText(content);
  return cleaned.split('\n').map((line, i) => (
    <div key={i} style={{ marginTop: i > 0 && line.trim() ? '4px' : 0 }}>
      {line.trim() ? renderFormattedLine(line) : <br />}
    </div>
  ));
}

function FloatingSweetieChat() {
  const { isAuthenticated, user } = useAuth();
  const [open, setOpen] = useState(false);
  const [collapsed, setCollapsed] = useState(() => localStorage.getItem('sweetie_collapsed') === '1');
  const [position, setPosition] = useState({ x: 0, y: 0 });
  const dragRef = useRef({ dragging: false, moved: false, startX: 0, startY: 0, origX: 0, origY: 0 });
  const [sessionId, setSessionId] = useState(null);
  const [input, setInput] = useState('');
  const [sending, setSending] = useState(false);
  const [messages, setMessages] = useState([
    {
      role: 'assistant',
      content:
        'Xin chào! Mình là Sweetie. Bạn đang tìm bánh kẹo ít đường, Keto, Vegan hay muốn tư vấn theo dị ứng?',
      suggestedProducts: [],
    },
  ]);

  useEffect(() => {
    localStorage.setItem('sweetie_collapsed', collapsed ? '1' : '0');
  }, [collapsed]);

  useEffect(() => {
    const handlePointerMove = (e) => {
      if (!dragRef.current.dragging) return;
      const dx = e.clientX - dragRef.current.startX;
      const dy = e.clientY - dragRef.current.startY;
      if (Math.abs(dx) > 4 || Math.abs(dy) > 4) {
        dragRef.current.moved = true;
      }
      const nextX = Math.min(0, Math.max(-(window.innerWidth - 160), dragRef.current.origX + dx));
      const nextY = Math.min(0, Math.max(-(window.innerHeight - 120), dragRef.current.origY + dy));
      setPosition({ x: nextX, y: nextY });
    };

    const handlePointerUp = () => {
      dragRef.current.dragging = false;
    };

    window.addEventListener('pointermove', handlePointerMove);
    window.addEventListener('pointerup', handlePointerUp);
    return () => {
      window.removeEventListener('pointermove', handlePointerMove);
      window.removeEventListener('pointerup', handlePointerUp);
    };
  }, []);

  const startDrag = (e) => {
    if (e.target.closest('button, a, input, textarea')) return;
    dragRef.current = {
      dragging: true,
      moved: false,
      startX: e.clientX,
      startY: e.clientY,
      origX: position.x,
      origY: position.y,
    };
  };

  const handleToggleAvatar = () => {
    if (dragRef.current.moved) {
      dragRef.current.moved = false;
      return;
    }
    setOpen((prev) => !prev);
  };

  const sendMessage = async (rawText) => {
    const text = (rawText || '').trim();
    if (!text || sending || !isAuthenticated) return;

    setInput('');
    setMessages((prev) => [...prev, { role: 'user', content: text }]);
    setSending(true);

    try {
      const res = await aiApi.sendChat({ sessionId, message: text });
      const data = res.data;
      if (data?.sessionId) {
        setSessionId(data.sessionId);
      }
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: data?.reply || 'Mình chưa tìm thấy thông tin phù hợp.',
          suggestedProducts: data?.suggestedProducts || [],
        },
      ]);
    } catch {
      setMessages((prev) => [
        ...prev,
        {
          role: 'assistant',
          content: 'Xin lỗi, phiên đăng nhập đã hết hạn hoặc Sweetie đang bận. Bạn thử lại sau nhé!',
          suggestedProducts: [],
        },
      ]);
    } finally {
      setSending(false);
    }
  };

  const handleSend = (e) => {
    e.preventDefault();
    sendMessage(input);
  };

  return (
    <div
      className="sweetie-floating-widget"
      style={{ transform: `translate3d(${position.x}px, ${position.y}px, 0)` }}
      onPointerDown={startDrag}
    >
      {open && (
        <div className="sweetie-chat-drawer">
          <div className="sweetie-drawer-header" style={{ cursor: 'grab' }}>
            <span>Trợ lý dinh dưỡng Sweetie</span>
            <div style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
              <button
                type="button"
                onClick={() => {
                  setOpen(false);
                  setCollapsed(true);
                }}
                style={{ background: 'transparent', border: 'none', color: '#fff', display: 'flex' }}
                aria-label="Thu gọn Sweetie"
                title="Thu gọn"
              >
                <Minus size={18} />
              </button>
              <button
                type="button"
                onClick={() => setOpen(false)}
                style={{ background: 'transparent', border: 'none', color: '#fff', display: 'flex' }}
                aria-label="Đóng chat"
                title="Đóng"
              >
                <X size={18} />
              </button>
            </div>
          </div>

          {!isAuthenticated ? (
            <div style={{ padding: '22px 18px', textAlign: 'center', fontSize: '13.5px', color: '#334155', lineHeight: 1.6 }}>
              <p style={{ margin: '0 0 14px' }}>
                Vui lòng <strong>đăng nhập</strong> để trò chuyện với <strong>Sweetie</strong> và nhận
                tư vấn dinh dưỡng cá nhân hóa theo hồ sơ của bạn.
              </p>
              <Link
                to="/login"
                className="login-nav-btn"
                style={{ width: '100%', justifyContent: 'center' }}
                onClick={() => setOpen(false)}
              >
                <LogIn size={16} />
                <span>Đăng nhập ngay</span>
              </Link>
              <div style={{ marginTop: '10px', fontSize: '12.5px', color: '#64748b' }}>
                Chưa có tài khoản?{' '}
                <Link
                  to="/register"
                  style={{ color: 'var(--emerald)', fontWeight: 600 }}
                  onClick={() => setOpen(false)}
                >
                  Đăng ký
                </Link>
              </div>
            </div>
          ) : (
            <>
              <div className="sweetie-messages-list">
                {messages.map((msg, idx) => (
                  <div key={idx} className={`sweetie-msg ${msg.role}`}>
                    <div className="sweetie-msg-bubble">
                      {idx === 0 && user?.fullName
                        ? `Chào ${user.fullName}! Mình là Sweetie. Bạn đang tìm bánh kẹo ít đường, Keto, Vegan hay muốn gợi ý theo hồ sơ dinh dưỡng?`
                        : renderMessageContent(msg.content)}
                    </div>
                    {msg.suggestedProducts && msg.suggestedProducts.length > 0 && (
                      <div className="sweetie-suggested-list">
                        {msg.suggestedProducts.map((p) => (
                          <Link
                            key={p.id}
                            to={`/products/${p.slug}`}
                            className="sweetie-suggested-item"
                            onClick={() => setOpen(false)}
                          >
                            <span className="name">{p.name}</span>
                            <span className="price" style={{ display: 'inline-flex', alignItems: 'center', gap: '4px' }}>
                              {formatCurrency(p.minPrice)}
                              <ExternalLink size={12} />
                            </span>
                          </Link>
                        ))}
                      </div>
                    )}
                  </div>
                ))}
                {sending && (
                  <div className="sweetie-msg assistant">
                    <div className="sweetie-msg-bubble">Sweetie đang suy nghĩ...</div>
                  </div>
                )}
              </div>

              <div className="sweetie-quick-actions">
                {QUICK_OPTIONS.map((opt) => (
                  <button
                    key={opt.label}
                    type="button"
                    className={`sweetie-quick-btn ${opt.primary ? 'primary' : ''}`}
                    disabled={sending}
                    onClick={() => sendMessage(opt.prompt)}
                  >
                    {opt.primary && <Sparkles size={13} />}
                    <span>{opt.label}</span>
                  </button>
                ))}
              </div>

              <form className="sweetie-chat-form" onSubmit={handleSend}>
                <input
                  type="text"
                  value={input}
                  onChange={(e) => setInput(e.target.value)}
                  placeholder="Hỏi Sweetie về bánh kẹo..."
                  disabled={sending}
                />
                <button type="submit" disabled={sending || !input.trim()} aria-label="Gửi tin nhắn">
                  <Send size={16} />
                </button>
              </form>
            </>
          )}
        </div>
      )}

      {!open && collapsed && (
        <div className="sweetie-collapsed-pill">
          <button
            type="button"
            className="sweetie-collapsed-open-btn"
            onClick={() => {
              setCollapsed(false);
              setOpen(true);
            }}
            aria-label="Mở chat với Sweetie"
          >
            <img src="/sweetie_wave.png" alt="Sweetie" className="sweetie-mini-avatar" />
            <span>Sweetie</span>
          </button>
          <button
            type="button"
            className="sweetie-expand-btn"
            onClick={() => setCollapsed(false)}
            aria-label="Phóng to Sweetie"
            title="Hiện lại bé Sweetie"
          >
            <Maximize2 size={14} />
          </button>
        </div>
      )}

      {!open && !collapsed && (
        <>
          <div className="sweetie-bubble-row">
            <button type="button" className="sweetie-chat-bubble" onClick={() => setOpen(true)}>
              <MessageCircle size={14} />
              <span>Chat với Sweetie</span>
            </button>
            <button
              type="button"
              className="sweetie-minimize-btn"
              onClick={() => setCollapsed(true)}
              aria-label="Thu gọn Sweetie"
              title="Thu gọn để không che nội dung"
            >
              <Minus size={14} />
            </button>
          </div>

          <button
            type="button"
            className="sweetie-avatar-btn"
            onClick={handleToggleAvatar}
            aria-label="Mở chat với Sweetie"
          >
            <img src="/sweetie_wave.png" alt="Sweetie Mascot" />
            <span className="sweetie-online-dot" />
          </button>
        </>
      )}

      {open && !collapsed && (
        <button
          type="button"
          className="sweetie-avatar-btn"
          onClick={handleToggleAvatar}
          aria-label="Đóng chat với Sweetie"
        >
          <img src="/sweetie_wave.png" alt="Sweetie Mascot" />
          <span className="sweetie-online-dot" />
        </button>
      )}
    </div>
  );
}

export default FloatingSweetieChat;
