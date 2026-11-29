# Phân Công Nhiệm Vụ Nhóm — Version 2 (The Sweet Lab)

Tài liệu phân công **Đợt 2 (Ver 2)** dành cho 3 thành viên (**Quân**, **Quang**, **Bảo**) nhằm hoàn thiện các tính năng còn thiếu trên Storefront, bổ sung gửi Email/QR thanh toán, và **mở rộng các màn hình quản lý nâng cao cho Admin Portal**.

Tất cả thành viên làm việc trên nhánh mới tách từ `dev`, tuân thủ kiến trúc **Layered Architecture** (`controller → service → service.impl → repository → entity`) và không chỉnh sửa chồng chéo file của nhau.

---

## 1. Thành viên 1: Quân
- **Nhánh Git đề xuất**: `feat/v2-quan-auth-allergen-contact`
- **Phạm vi nghiệp vụ**: Hoàn thiện tài khoản (Quên mật khẩu), Bảo vệ sức khỏe khách hàng (Cảnh báo dị ứng), Fix điều hướng & **Admin Quản lý Liên hệ / Góp ý**.

### Danh sách file & nhiệm vụ chi tiết
- **Backend (`the-sweet-lab-be`)**:
  - Cấu hình `spring-boot-starter-mail` (`JavaMailSender`) để gửi Email thật cho luồng `/api/v1/auth/forgot-password` (gửi mã/link đặt lại mật khẩu) và xác nhận đơn hàng.
  - Tạo `ContactMessage` (entity/repository), `ContactController.java`, `ContactService.java` & `ContactServiceImpl.java`:
    - `POST /api/v1/contacts`: Nhận tin nhắn từ trang **Giới thiệu (Liên hệ nhà sáng lập)**, lưu DB và gửi email thông báo.
    - `GET /api/v1/admin/contacts` & `PUT /api/v1/admin/contacts/{id}/status`: Cho phép Admin xem, lọc (`NEW`, `REPLIED`, `ARCHIVED`) và đánh dấu đã phản hồi.
- **Frontend (`the-sweet-lab-fe`)**:
  - Tạo `src/pages/ForgotPasswordPage.jsx` & `src/pages/ResetPasswordPage.jsx`, gắn link **"Quên mật khẩu?"** tại `LoginPage.jsx`.
  - Nâng cấp `ProductDetailPage.jsx`: đối chiếu `allergens` của sản phẩm với `NutritionProfile.allergens` của khách đang đăng nhập để hiển thị **Banner cảnh báo dị ứng** nổi bật.
  - Tạo `src/pages/NotFoundPage.jsx` (route `*` và route `/wishlist` fallback) & sửa các link tĩnh trong `Footer.jsx` để điều hướng đúng.
- **Admin (`the-sweet-lab-admin`) — Mở rộng quản lý**:
  - Tạo `src/pages/ContactsManagePage.jsx` + `src/api/contactAdminApi.js`: Quản lý danh sách tin nhắn/góp ý gửi đến nhà sáng lập và cập nhật trạng thái xử lý.

---

## 2. Thành viên 2: Quang
- **Nhánh Git đề xuất**: `feat/v2-quang-invoice-vietqr`
- **Phạm vi nghiệp vụ**: Thanh toán QR động (**VietQR**), In Hóa đơn cho khách & **Admin Quản lý Hóa đơn / Đối soát Thanh toán**.

### Danh sách file & nhiệm vụ chi tiết
- **Backend (`the-sweet-lab-be`)**:
  - Tạo `AdminInvoiceController.java`, `InvoiceService.java` & `InvoiceServiceImpl.java`:
    - `GET /api/v1/admin/invoices`: Danh sách hóa đơn/giao dịch thanh toán (`Payment` + `Order`), lọc theo phương thức (`COD`, `BANKING`), trạng thái (`PENDING`, `PAID`, `FAILED`) và khoảng ngày.
    - `GET /api/v1/admin/invoices/{orderId}` & `GET /api/v1/orders/{orderId}/invoice`: Xuất dữ liệu hóa đơn chuẩn (thông tin cửa hàng, khách hàng, chi tiết món, giảm giá voucher, phí ship, tổng cộng).
- **Frontend (`the-sweet-lab-fe`)**:
  - Nâng cấp `CheckoutPage.jsx` & `OrdersPage.jsx`: Khi chọn phương thức `BANKING`, hiển thị **mã QR VietQR động** (tự điền sẵn số tiền `totalAmount` và nội dung chuyển khoản `orderCode`).
  - Bổ sung nút **"Xem & In Hóa đơn"** trên `OrdersPage.jsx` (hỗ trợ in / lưu PDF bằng CSS `@media print`).
- **Admin (`the-sweet-lab-admin`) — Mở rộng quản lý**:
  - Tạo `src/pages/InvoicesManagePage.jsx` + `src/api/invoiceAdminApi.js`:
    - Bảng quản lý hóa đơn & đối soát thanh toán (`PAID` / `PENDING` / `REFUNDED`).
    - Modal xem trước & nút **In Hóa đơn / Phiếu giao hàng** để dán kiện hàng.

---

## 3. Thành viên 3: Bảo
- **Nhánh Git đề xuất**: `feat/v2-bao-inventory-export`
- **Phạm vi nghiệp vụ**: **Admin Quản lý Tồn kho (Low-Stock Alert)**, **Xuất báo cáo Excel/CSV**, Nhật ký hành vi người dùng & Kiểm thử bổ sung.

### Danh sách file & nhiệm vụ chi tiết
- **Backend (`the-sweet-lab-be`)**:
  - Tạo `AdminInventoryController.java`, `InventoryService.java` & `InventoryServiceImpl.java`:
    - `GET /api/v1/admin/inventory`: Liệt kê tất cả `ProductVariant` kèm tồn kho, lọc nhanh sản phẩm **sắp hết hàng** (`stockQuantity <= threshold`) hoặc hết hàng (`stockQuantity == 0`).
    - `PATCH /api/v1/admin/inventory/{variantId}/stock`: Cập nhật nhanh số lượng tồn kho (`stockQuantity`) trực tiếp từ bảng.
  - Bổ sung endpoint xuất CSV vào `ReportController.java` (`GET /api/v1/admin/reports/export-csv`) cho đơn hàng & doanh thu theo khoảng ngày.
  - Bổ sung `GET /api/v1/admin/tracking/summary` (thống kê từ khóa tìm kiếm hot / sản phẩm được xem nhiều từ `UserBehaviorLog`).
  - Viết Unit/Integration Test trong `src/test/java/com/sweetlab/backend/` cho `AiAdvisorServiceImpl`, `InventoryServiceImpl`, `InvoiceServiceImpl`.
- **Admin (`the-sweet-lab-admin`) — Mở rộng quản lý**:
  - Tạo `src/pages/InventoryManagePage.jsx` + `src/api/inventoryAdminApi.js`: Màn hình quản lý kho hàng tập trung, cảnh báo đỏ các biến thể sắp hết hàng và cho phép nhập kho nhanh tại chỗ.
  - Nâng cấp `DashboardPage.jsx`: Thêm widget **"Sản phẩm sắp hết hàng"**, **"Từ khóa khách tìm kiếm nhiều"** và nút **Xuất báo cáo CSV**.
  - Tạo `src/pages/NotFoundPage.jsx` cho Admin (`AppRouter.jsx` route `*`).

---

## Tổng hợp các tab Quản lý mới ở Admin Portal (Ver 2)
Sau khi hoàn thành Ver 2, `AdminLayout.jsx` sẽ có thêm 3 màn hình quản lý mới:
1. **Kho hàng (`/inventory`)** — Bảo phụ trách (Cảnh báo hết hàng, nhập kho nhanh).
2. **Hóa đơn & Đối soát (`/invoices`)** — Quang phụ trách (Đối soát thanh toán, in hóa đơn/phiếu giao hàng).
3. **Liên hệ & Góp ý (`/contacts`)** — Quân phụ trách (Quản lý tin nhắn gửi đến nhà sáng lập).

---

## Quy trình Git & Chống xung đột
1. Pull `dev` mới nhất trước khi tách nhánh:
   ```bash
   git checkout dev
   git pull origin dev
   git checkout -b <ten-nhanh-ver2>
   ```
2. Không tự ý sửa chéo file `AppRouter.jsx`, `AdminLayout.jsx`, `SecurityConfig.java` trước khi hoàn tất phần code chính; khi mở Pull Request vào `dev`, ghi rõ các route/endpoint mới cần nối.
3. Chạy kiểm tra build trước khi tạo PR:
   - Backend: `.\mvnw.cmd test`
   - Frontend / Admin: `npm run build` & `npm run lint`
