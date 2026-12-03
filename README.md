# The Sweet Lab

Nền tảng thương mại điện tử chuyên biệt cho dòng sản phẩm **bánh ngọt & đồ ăn vặt lành mạnh** (ít đường, thuần chay, không gluten, keto), tích hợp **Hồ sơ Dinh dưỡng – Dị ứng** và **Trợ lý AI tư vấn (Sweetie)** sử dụng RAG + Vector Search trên MariaDB.

---

## 1. Cấu trúc dự án

```text
Group_Report_Final/
├── the-sweet-lab-be/       # Backend RESTful API (Java 21, Spring Boot 3.4.5)
├── the-sweet-lab-fe/       # Storefront cho khách hàng (React 19, Vite 8)
└── the-sweet-lab-admin/    # Admin Portal cho quản trị viên (React 19, Vite 8)
```

---

## 2. Công nghệ sử dụng

- **Backend**: Java 21, Spring Boot 3.4.5 (Web MVC, Data JPA / Hibernate, Security, Validation, Mail SMTP), JJWT 0.12.6, Springdoc OpenAPI / Swagger UI 2.8.6.
- **AI & Vector Search**: Spring AI 1.0.0 (`TransformersEmbeddingModel` ONNX cục bộ sinh vector 384 chiều, Groq OpenAI-compatible Chat API, Function Calling `SweetieTools`).
- **Cơ sở dữ liệu**: MariaDB 12.x (lưu dữ liệu quan hệ ACID và bảng `product_vectors` kiểu `VECTOR(384)`).
- **Frontend**: React 19.3.1, React Router DOM 7.18.7, Axios 1.21.1, Lucide React, Vite 8.3.6, Oxlint 1.90.0.
- **Tích hợp dịch vụ**: PayOS (VietQR + Webhook), Cloudinary (lưu trữ ảnh), Gmail SMTP (xác thực email, quên mật khẩu, liên hệ), Server-Sent Events (SSE).

---

## 3. Tính năng chính

### Phân hệ Khách hàng (`the-sweet-lab-fe`)
- **Xác thực & Bảo mật**: Đăng ký tài khoản kèm xác thực email kích hoạt (`PENDING_VERIFICATION` → `ACTIVE`), đăng nhập JWT (Access/Refresh Token), quên & đặt lại mật khẩu.
- **Khám phá sản phẩm**: Tìm kiếm, lọc theo danh mục, thương hiệu, thẻ dinh dưỡng, khoảng giá; xem chi tiết biến thể, thông số dinh dưỡng và **cảnh báo dị ứng** đối chiếu với hồ sơ cá nhân.
- **Dinh dưỡng & Trợ lý AI**: Tự thiết lập Hồ sơ Dinh dưỡng & Dị ứng (trống mặc định khi mới đăng ký), công cụ tính **BMI / TDEE** và chatbot **Sweetie** tư vấn sản phẩm theo ngữ cảnh thực tế.
- **Giỏ hàng & Thanh toán**: Hỗ trợ giỏ hàng khách vãng lai (`guestSessionId`) và thành viên; đồng bộ giá & suất **Flash Sale**, áp mã **Voucher**, đặt hàng **COD** hoặc **PayOS VietQR**, theo dõi và hủy đơn `PENDING`.
- **Tương tác**: Danh sách yêu thích (`Wishlist`), đánh giá đơn hàng đã giao (`DELIVERED`) kèm ảnh, gửi liên hệ qua email.

### Phân hệ Quản trị (`the-sweet-lab-admin`)
- **Dashboard**: Thống kê doanh thu, đơn hàng, sản phẩm bán chạy theo thời gian.
- **Quản lý danh mục & sản phẩm**: CRUD Sản phẩm (kèm biến thể, ảnh, dinh dưỡng, dị ứng), Danh mục, Thương hiệu và phân tích doanh thu theo thương hiệu.
- **Quản lý khuyến mãi**: Tạo, gia hạn, bật/tắt **Flash Sale** và **Voucher**; tự động khóa chỉnh sửa khi chương trình đã kết thúc hoặc Voucher đã hết hạn.
- **Quản lý đơn hàng, người dùng & đánh giá**: Cập nhật trạng thái đơn/vận chuyển/thanh toán (khóa sửa đơn ở trạng thái kết thúc), khóa/mở khóa tài khoản khách hàng (bảo vệ tài khoản `ADMIN` và chính mình), kiểm duyệt đánh giá (`VISIBLE` / `HIDDEN`).

---

## 4. Hướng dẫn cài đặt và chạy dự án

### Yêu cầu môi trường
- **Java JDK 21**
- **Node.js 18+** & **npm**
- **MariaDB 12.x**

### Bước 1: Chuẩn bị cơ sở dữ liệu
Chạy duy nhất file [init.sql](file:///d:/HK9/WWW/Group_Report_Final/the-sweet-lab-be/src/main/resources/db/init.sql) trên MariaDB (cổng mặc định `3306`) để khởi tạo database `the_sweet_lab`, toàn bộ 30 bảng và dữ liệu mẫu ban đầu.

### Bước 2: Cấu hình biến môi trường Backend
Tạo file `.env` trong `the-sweet-lab-be/` với các khóa cấu hình cần thiết:
- Kết nối DB: `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`
- Bảo mật JWT: `JWT_SECRET`
- Mail SMTP: `MAIL_HOST`, `MAIL_PORT`, `MAIL_USERNAME`, `MAIL_PASSWORD`, `FRONTEND_URL`
- Tích hợp bên ngoài: `GROQ_API_KEY`, `CLOUDINARY_*`, `PAYOS_*`

### Bước 3: Chạy các dịch vụ

**1. Backend (`http://localhost:8080`)**
```bash
cd the-sweet-lab-be
./mvnw spring-boot:run
```
- Swagger UI: `http://localhost:8080/swagger-ui.html`

**2. Storefront Khách hàng (`http://localhost:5173`)**
```bash
cd the-sweet-lab-fe
npm install
npm run dev
```

**3. Admin Portal (`http://localhost:5174`)**
```bash
cd the-sweet-lab-admin
npm install
npm run dev
```

---

## 5. Tài khoản mẫu (`init.sql`)

Mật khẩu mặc định: **`SweetLab@2026`**

| Vai trò | Email |
| :--- | :--- |
| `ADMIN` | `admin@thesweetlab.vn` |
| `CUSTOMER` | `minhanh.nguyen@gmail.com` |
| `CUSTOMER` | `hoangnam.tran@gmail.com` |

---

## 6. Hướng dẫn sử dụng Swagger UI

Sau khi khởi chạy Backend (`the-sweet-lab-be`), bạn có thể xem và test trực tiếp toàn bộ REST API qua Swagger UI:

1. **Truy cập Swagger UI**: `http://localhost:8080/swagger-ui.html` *(hoặc xem OpenAPI JSON tại `http://localhost:8080/v3/api-docs`)*.
2. **Test API công khai**: Các endpoint như `/api/v1/products/**`, `/api/v1/categories/**`, `/api/v1/brands/**`, `/api/v1/flash-sales/**` có thể bấm **Try it out** → **Execute** trực tiếp không cần đăng nhập.
3. **Test API yêu cầu xác thực (`CUSTOMER` / `ADMIN`)**:
   - Mở mục **Auth** → chọn `POST /api/v1/auth/login` → bấm **Try it out**.
   - Nhập `email` và `password` mẫu (ví dụ `admin@thesweetlab.vn` hoặc `minhanh.nguyen@gmail.com` / `SweetLab@2026`) → bấm **Execute**.
   - Copy giá trị `accessToken` trong JSON phản hồi (`data.accessToken`).
   - Cuộn lên đầu trang, bấm nút **Authorize** (`bearerAuth`) → dán chuỗi `accessToken` vào ô **Value** *(không cần gõ chữ `Bearer ` phía trước)* → bấm **Authorize** → **Close**.
   - Từ lúc này, bạn có thể gọi các API cần đăng nhập (`/api/v1/orders/**`, `/api/v1/profile/**`, `/api/v1/admin/**`, v.v.).

---

## 7. Kiểm thử & Tài liệu kỹ thuật

- **Chạy Unit & Integration Test Backend**:
  ```bash
  cd the-sweet-lab-be
  ./mvnw test
  ```
- **Build & Lint Frontend**:
  ```bash
  cd the-sweet-lab-fe && npm run build && npm run lint
  cd the-sweet-lab-admin && npm run build && npm run lint
  ```
