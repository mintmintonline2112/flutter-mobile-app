# Quản lý khách hàng và hóa đơn (Spring Web API + Flutter)

- `database/FlutterDB.sql`: tạo database, bảng và dữ liệu mẫu
- `database/NangCap.sql`: thêm bảng sản phẩm trong hóa đơn, bảng hạn thanh toán và bảng đăng nhập (kèm tài khoản demo), không sửa hai bảng của đề
- `database/DuLieuMau.sql`: thêm dữ liệu mẫu cho trang Tổng quan (không bắt buộc, chạy một lần)
- `backend/`: Spring Boot, chạy ở cổng 8080
- `frontend/`: Flutter, chạy trên web và Android

## Cách chạy

1. Bật MySQL/MariaDB trong Laragon. Trên máy mới, chạy file `database/FlutterDB.sql` một lần (bằng HeidiSQL).
   Sau đó chạy `database/NangCap.sql`; thiếu file này thì backend không khởi động được. Cập nhật code mới thì chạy lại file này, dữ liệu cũ vẫn giữ nguyên.
   Tài khoản database nằm trong `backend/src/main/resources/application.properties` (mặc định `root`, không mật khẩu).
2. Mở terminal thứ nhất (cần JDK 25):

   ```powershell
   cd backend
   .\mvnw.cmd spring-boot:run
   ```

3. Mở terminal thứ hai:

   ```powershell
   cd frontend
   flutter run -d chrome
   ```

Đăng nhập bằng tài khoản demo `admin@gmail.com` / `admin#123` (do `NangCap.sql` tạo sẵn).
Muốn dùng tài khoản khác hoặc quên mật khẩu: chạy `DELETE FROM app_user;` trong `FlutterDB` rồi mở lại app để tạo tài khoản mới (khách hàng và hóa đơn vẫn còn).

Chạy test: `.\mvnw.cmd test` trong `backend`, `flutter test` trong `frontend`.

## App Android

Cần Android SDK. Điện thoại phải cùng mạng với máy chạy backend; thay IP bên dưới bằng IP của máy đó (xem bằng `ipconfig`).

```powershell
cd frontend
flutter build apk --dart-define=API_URL=http://192.168.1.228:8080/api
```

File tạo ra: `frontend/build/app/outputs/flutter-apk/app-release.apk`. IP đổi thì phải build lại.

Mở máy ảo: `flutter emulators --launch flutter_phone`

## Cấu trúc thư mục

```
backend/src/main/java/com/example/backend/
  common/        Phần dùng chung
    config/        Cấu hình CORS và đăng nhập
    exception/     Các lỗi và chỗ xử lý lỗi chung
    repository/    BaseRepository, mọi repository kế thừa
    util/          StreamUtils, TextUtils
  entity/        Bảng trong database
  dto/           Dữ liệu nhận vào và trả ra của API
  mapper/        Chuyển đổi entity <-> dto
  repository/    Truy vấn database
  service/       Xử lý nghiệp vụ
  controller/    Khai báo URL

frontend/lib/
  main.dart, app.dart   Khởi động và khai báo đường dẫn trang
  core/                 Phần dùng chung
    theme.dart            Màu sắc và kiểu nút, ô nhập, thẻ
    api/                  ApiClient gửi request, Session giữ phiên đăng nhập
    state/                LoadViewModel: đang tải / có dữ liệu / lỗi
    utils/                Định dạng tiền, ngày và kiểm tra dữ liệu nhập
    widgets/              Khung trang, bảng, form, hộp thoại
  features/             Mỗi tính năng một thư mục
    auth/
    customers/
    invoices/
    dashboard/
```

## API

Trừ `status`, `setup` và `login`, mọi API đều cần header `Authorization: Bearer <token>`.
Danh sách trả về từng trang: `page` tính từ 0, `size` mặc định 20.

| Method | URL | Chức năng |
|---|---|---|
| GET | `/api/auth/status` | Đã có tài khoản chưa |
| POST | `/api/auth/setup` | Tạo tài khoản đầu tiên |
| POST | `/api/auth/login`, `/api/auth/logout` | Đăng nhập, đăng xuất |
| GET | `/api/dashboard` | Số liệu trang Tổng quan |
| GET | `/api/customers?name=&page=&size=` | Danh sách, tìm theo tên |
| POST | `/api/customers` | Thêm khách hàng |
| GET, PUT, DELETE | `/api/customers/{id}` | Xem, sửa, xóa khách hàng |
| GET | `/api/customers/{id}/invoices?status=&payment=&total=&from=&to=&overdue=&page=&size=` | Hóa đơn mới nhất trước, lọc được nhiều điều kiện cùng lúc. Quá hạn: `Sent` và đã qua `dueDate` (mặc định 7 ngày sau ngày tạo) |
| GET | `/api/customers/{id}/invoices/summary` | Số hóa đơn và tổng tiền |
| POST | `/api/customers/{id}/invoices` | Thêm hóa đơn; có `items` thì tổng tiền tự cộng |
| PUT, DELETE | `/api/customers/{id}/invoices/{invoiceId}` | Sửa, xóa hóa đơn |
