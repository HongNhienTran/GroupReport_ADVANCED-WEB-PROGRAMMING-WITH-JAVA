import { useState } from 'react';
import {
  Activity,
  Camera,
  HeartPulse,
  Loader2,
  Sparkles,
  Trash2,
  Upload,
  Utensils,
} from 'lucide-react';
import MainLayout from '../layouts/MainLayout';
import ProductCard from '../components/common/ProductCard';
import { aiApi } from '../api/aiApi';
import '../styles/ai-tools.css';

const MODES = [
  {
    id: 'BMI_NUTRITION',
    title: 'Tính BMI & Thực đơn',
    subtitle: 'Tính BMI, TDEE & gợi ý bánh healthy',
    icon: Activity,
  },
  {
    id: 'BODY_CHECK',
    title: 'Khám nhanh qua ảnh',
    subtitle: 'AI nhận xét tổng quan vóc dáng',
    icon: Camera,
  },
  {
    id: 'MEAL_CHECK',
    title: 'Soi calo bữa ăn',
    subtitle: 'Chụp đồ ăn để AI ước lượng dinh dưỡng',
    icon: Utensils,
  },
];

function compressImageToBase64(file) {
  return new Promise((resolve, reject) => {
    const reader = new FileReader();
    reader.onerror = () => reject(new Error('Không đọc được file ảnh'));
    reader.onload = () => {
      const img = new Image();
      img.onerror = () => reject(new Error('Định dạng ảnh không hợp lệ'));
      img.onload = () => {
        const maxDim = 1024;
        let { width, height } = img;
        if (width > maxDim || height > maxDim) {
          const ratio = Math.min(maxDim / width, maxDim / height);
          width = Math.round(width * ratio);
          height = Math.round(height * ratio);
        }
        const canvas = document.createElement('canvas');
        canvas.width = width;
        canvas.height = height;
        const ctx = canvas.getContext('2d');
        ctx.drawImage(img, 0, 0, width, height);
        const dataUrl = canvas.toDataURL('image/jpeg', 0.82);
        resolve({ dataUrl, mimeType: 'image/jpeg' });
      };
      img.src = reader.result;
    };
    reader.readAsDataURL(file);
  });
}

function AiToolsPage() {
  const [mode, setMode] = useState('BMI_NUTRITION');
  const [form, setForm] = useState({
    heightCm: 165,
    weightKg: 58,
    age: 24,
    gender: 'FEMALE',
    activityLevel: 'MODERATE',
    goal: 'LOSE_WEIGHT',
    notes: '',
  });
  const [imagePreview, setImagePreview] = useState('');
  const [imageMimeType, setImageMimeType] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [result, setResult] = useState(null);

  const handleFieldChange = (field, value) => {
    setForm((prev) => ({ ...prev, [field]: value }));
  };

  const handleImageUpload = async (e) => {
    const file = e.target.files?.[0];
    if (!file) return;
    setError('');
    try {
      const { dataUrl, mimeType } = await compressImageToBase64(file);
      setImagePreview(dataUrl);
      setImageMimeType(mimeType);
    } catch (err) {
      setError(err.message || 'Không thể xử lý ảnh tải lên.');
    }
  };

  const handleAnalyze = async (e) => {
    e.preventDefault();
    setError('');

    if (mode !== 'BMI_NUTRITION' && !imagePreview) {
      setError('Vui lòng tải lên 1 ảnh để AI phân tích nhanh.');
      return;
    }

    setLoading(true);
    try {
      const payload = {
        mode,
        heightCm: form.heightCm ? Number(form.heightCm) : null,
        weightKg: form.weightKg ? Number(form.weightKg) : null,
        age: form.age ? Number(form.age) : null,
        gender: form.gender,
        activityLevel: form.activityLevel,
        goal: form.goal,
        notes: form.notes?.trim() || null,
        imageBase64: imagePreview || null,
        imageMimeType: imageMimeType || null,
      };
      const res = await aiApi.analyzeNutrition(payload);
      setResult(res.data?.data || null);
    } catch (err) {
      const message =
        err.response?.data?.message || 'Không thể kết nối máy chủ AI. Vui lòng thử lại sau.';
      setError(message);
    } finally {
      setLoading(false);
    }
  };

  return (
    <MainLayout>
      <section className="ai-tools-page">
        <div className="container">
          <div className="ai-hero-banner">
            <div>
              <div className="ai-hero-badge">
                <Sparkles size={14} />
                Cẩm nang AI Trải nghiệm • The Sweet Lab
              </div>
              <h1>Trợ lý AI Dinh dưỡng &amp; Khám nhanh</h1>
              <p>
                Tính nhanh chỉ số BMI, TDEE, hoặc tải ảnh cơ thể / bữa ăn để AI tư vấn chế độ ăn
                uống lành mạnh và đề xuất các dòng bánh kẹo organic phù hợp nhất cho bạn.
              </p>
            </div>
          </div>

          <div className="ai-mode-tabs" role="tablist" aria-label="Chọn công cụ AI">
            {MODES.map((item) => {
              const Icon = item.icon;
              return (
                <button
                  key={item.id}
                  type="button"
                  role="tab"
                  aria-selected={mode === item.id}
                  className={`ai-mode-tab ${mode === item.id ? 'active' : ''}`}
                  onClick={() => {
                    setMode(item.id);
                    setError('');
                  }}
                >
                  <div className="ai-mode-tab-icon">
                    <Icon size={20} />
                  </div>
                  <div>
                    <strong>{item.title}</strong>
                    <span>{item.subtitle}</span>
                  </div>
                </button>
              );
            })}
          </div>

          <div className="ai-workspace-grid">
            <form className="ai-card" onSubmit={handleAnalyze}>
              <h2 className="ai-card-title">
                <HeartPulse size={18} color="var(--emerald)" />
                Thông tin phân tích
              </h2>

              <div className="ai-form-grid">
                <div className="ai-field">
                  <label htmlFor="ai-height">Chiều cao (cm)</label>
                  <input
                    id="ai-height"
                    type="number"
                    min="50"
                    max="250"
                    value={form.heightCm}
                    onChange={(e) => handleFieldChange('heightCm', e.target.value)}
                  />
                </div>

                <div className="ai-field">
                  <label htmlFor="ai-weight">Cân nặng (kg)</label>
                  <input
                    id="ai-weight"
                    type="number"
                    min="20"
                    max="300"
                    step="0.5"
                    value={form.weightKg}
                    onChange={(e) => handleFieldChange('weightKg', e.target.value)}
                  />
                </div>

                <div className="ai-field">
                  <label htmlFor="ai-age">Tuổi</label>
                  <input
                    id="ai-age"
                    type="number"
                    min="10"
                    max="120"
                    value={form.age}
                    onChange={(e) => handleFieldChange('age', e.target.value)}
                  />
                </div>

                <div className="ai-field">
                  <label htmlFor="ai-gender">Giới tính</label>
                  <select
                    id="ai-gender"
                    value={form.gender}
                    onChange={(e) => handleFieldChange('gender', e.target.value)}
                  >
                    <option value="FEMALE">Nữ</option>
                    <option value="MALE">Nam</option>
                  </select>
                </div>

                <div className="ai-field full">
                  <label htmlFor="ai-activity">Mức độ vận động</label>
                  <select
                    id="ai-activity"
                    value={form.activityLevel}
                    onChange={(e) => handleFieldChange('activityLevel', e.target.value)}
                  >
                    <option value="SEDENTARY">Ít vận động (làm văn phòng)</option>
                    <option value="LIGHT">Nhẹ (tập 1-3 buổi/tuần)</option>
                    <option value="MODERATE">Trung bình (tập 3-5 buổi/tuần)</option>
                    <option value="ACTIVE">Năng động (tập 6-7 buổi/tuần)</option>
                    <option value="VERY_ACTIVE">Rất cao (vận động viên)</option>
                  </select>
                </div>

                <div className="ai-field full">
                  <label htmlFor="ai-goal">Mục tiêu sức khỏe</label>
                  <select
                    id="ai-goal"
                    value={form.goal}
                    onChange={(e) => handleFieldChange('goal', e.target.value)}
                  >
                    <option value="LOSE_WEIGHT">Giảm cân / Giảm mỡ lành mạnh</option>
                    <option value="MAINTAIN">Giữ dáng &amp; Ăn vặt sạch (Clean Eating)</option>
                    <option value="GAIN_MUSCLE">Tăng cơ &amp; Bổ sung năng lượng</option>
                    <option value="LOW_SUGAR">Kiểm soát đường huyết (Sugar-Free / Keto)</option>
                  </select>
                </div>

                <div className="ai-field full">
                  <label>
                    {mode === 'MEAL_CHECK'
                      ? 'Ảnh bữa ăn / món ăn vặt'
                      : mode === 'BODY_CHECK'
                        ? 'Ảnh chụp cơ thể (khám nhanh)'
                        : 'Ảnh đính kèm (tùy chọn)'}
                  </label>
                  {imagePreview ? (
                    <div className="ai-upload-preview">
                      <img src={imagePreview} alt="Ảnh tải lên để AI phân tích" />
                      <button
                        type="button"
                        className="ai-remove-img-btn"
                        onClick={() => {
                          setImagePreview('');
                          setImageMimeType('');
                        }}
                      >
                        <Trash2 size={13} />
                        Xóa ảnh
                      </button>
                    </div>
                  ) : (
                    <label className="ai-upload-box">
                      <Upload size={22} color="var(--emerald)" />
                      <div style={{ fontSize: '13px', fontWeight: 600, marginTop: '6px' }}>
                        Chọn ảnh từ thiết bị
                      </div>
                      <div style={{ fontSize: '11.5px', color: 'var(--slate)', marginTop: '2px' }}>
                        Hỗ trợ JPG, PNG (tự động nén nhẹ trước khi gửi)
                      </div>
                      <input
                        type="file"
                        accept="image/*"
                        style={{ display: 'none' }}
                        onChange={handleImageUpload}
                      />
                    </label>
                  )}
                </div>

                <div className="ai-field full">
                  <label htmlFor="ai-notes">Ghi chú thêm (dị ứng, khẩu vị, tình trạng...)</label>
                  <textarea
                    id="ai-notes"
                    rows={2}
                    placeholder="Ví dụ: Dị ứng đậu phộng, thích vị matcha, hay đói buổi chiều..."
                    value={form.notes}
                    onChange={(e) => handleFieldChange('notes', e.target.value)}
                  />
                </div>
              </div>

              {error && <div className="ai-error-box">{error}</div>}

              <button type="submit" className="ai-submit-btn" disabled={loading}>
                {loading ? (
                  <>
                    <Loader2 size={18} className="spin" />
                    AI đang phân tích...
                  </>
                ) : (
                  <>
                    <Sparkles size={18} />
                    Phân tích &amp; Đề xuất ngay
                  </>
                )}
              </button>
            </form>

            <div className="ai-card">
              {!result ? (
                <div className="ai-empty-state">
                  <Sparkles size={40} color="var(--emerald)" />
                  <h3>Sẵn sàng phân tích dinh dưỡng cá nhân hóa</h3>
                  <p style={{ maxWidth: '460px', margin: '0 auto', fontSize: '13.5px', lineHeight: 1.6 }}>
                    Nhập thông số cơ thể hoặc tải ảnh lên bên trái, sau đó nhấn{' '}
                    <strong>Phân tích &amp; Đề xuất ngay</strong> để nhận báo cáo BMI, TDEE,
                    lời khuyên AI và danh sách bánh kẹo Sweet Lab phù hợp nhất.
                  </p>
                </div>
              ) : (
                <div>
                  <div className="ai-card-title">
                    <Sparkles size={18} color="var(--emerald)" />
                    Kết quả phân tích của bạn
                    {result.aiProvider && (
                      <span className="ai-provider-badge">{result.aiProvider}</span>
                    )}
                  </div>

                  {result.bmi != null && (
                    <div className="ai-metrics-grid">
                      <div className="ai-metric-box">
                        <span>Chỉ số BMI</span>
                        <strong>{result.bmi}</strong>
                        <small>{result.bmiCategory}</small>
                      </div>
                      <div className="ai-metric-box">
                        <span>BMR (Nền)</span>
                        <strong>{Math.round(result.bmr)}</strong>
                        <small>kcal / ngày</small>
                      </div>
                      <div className="ai-metric-box">
                        <span>TDEE (Tiêu hao)</span>
                        <strong>{Math.round(result.tdee)}</strong>
                        <small>kcal / ngày</small>
                      </div>
                      <div className="ai-metric-box">
                        <span>Calo mục tiêu</span>
                        <strong>{result.targetCalories}</strong>
                        <small>kcal / ngày</small>
                      </div>
                    </div>
                  )}

                  {result.proteinGrams != null && (
                    <div className="ai-macros-row">
                      <span className="ai-macro-pill">Đạm (Protein): {result.proteinGrams}g</span>
                      <span className="ai-macro-pill">Tinh bột (Carbs): {result.carbsGrams}g</span>
                      <span className="ai-macro-pill">Chất béo tốt (Fat): {result.fatGrams}g</span>
                    </div>
                  )}

                  {result.summary && <div className="ai-summary-box">{result.summary}</div>}

                  {result.photoAnalysis && (
                    <div className="ai-summary-box" style={{ background: '#f8fafc', borderColor: '#cbd5e1' }}>
                      <strong style={{ display: 'block', marginBottom: '4px' }}>
                        Nhận xét từ hình ảnh:
                      </strong>
                      {result.photoAnalysis}
                    </div>
                  )}

                  {result.recommendations?.length > 0 && (
                    <>
                      <strong style={{ display: 'block', marginBottom: '8px', fontSize: '14px' }}>
                        Đề xuất dinh dưỡng dành riêng cho bạn:
                      </strong>
                      <ul className="ai-tips-list">
                        {result.recommendations.map((tip, idx) => (
                          <li key={idx}>{tip}</li>
                        ))}
                      </ul>
                    </>
                  )}

                  {result.disclaimer && <div className="ai-disclaimer">{result.disclaimer}</div>}
                </div>
              )}
            </div>
          </div>

          {result?.suggestedProducts?.length > 0 && (
            <div className="ai-products-section">
              <div className="section-header" style={{ marginBottom: '18px' }}>
                <div>
                  <h2 className="section-title">Sản phẩm The Sweet Lab phù hợp với bạn</h2>
                  <p className="section-subtitle">
                    Gợi ý tự động theo mục tiêu dinh dưỡng và khẩu vị của bạn
                  </p>
                </div>
              </div>
              <div className="ai-products-grid">
                {result.suggestedProducts.map((product) => (
                  <ProductCard key={product.id} product={product} />
                ))}
              </div>
            </div>
          )}
        </div>
      </section>
    </MainLayout>
  );
}

export default AiToolsPage;
