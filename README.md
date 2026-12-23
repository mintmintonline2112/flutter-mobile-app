# Quản lý khách hàng và hóa đơn (Spring Web API + Flutter)

- `database/FlutterDB.sql`: tạo database, bảng và dữ liệu mẫu
- `database/DuLieuMau.sql`: thêm dữ liệu mẫu cho trang Tổng quan (không bắt buộc, chạy một lần)
- `backend/`: Spring Boot, chạy ở cổng 8080
- `frontend/`: Flutter, chạy trên web và Android

## Cách chạy

1. Bật MySQL/MariaDB trong Laragon. Trên máy mới, chạy file `database/FlutterDB.sql` một lần (bằng HeidiSQL).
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
    config/        Cấu hình CORS
    exception/     Lỗi 404 và chỗ xử lý lỗi chung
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
    api/                  ApiClient gửi request
    state/                LoadViewModel: đang tải / có dữ liệu / lỗi
    utils/                Định dạng tiền, ngày và kiểm tra dữ liệu nhập
    widgets/              Khung trang, bảng, form, hộp thoại
  features/             Mỗi tính năng một thư mục
    customers/
    invoices/
    dashboard/
```

## API

| Method | URL | Chức năng |
|---|---|---|
| GET | `/api/dashboard` | Số liệu trang Tổng quan |
| GET | `/api/customers?name=` | Danh sách, tìm theo tên |
| POST | `/api/customers` | Thêm khách hàng |
| GET, PUT, DELETE | `/api/customers/{id}` | Xem, sửa, xóa khách hàng |
| GET | `/api/customers/{id}/invoices?status=&payment=&total=` | Hóa đơn mới nhất trước, có tìm kiếm |
| GET | `/api/customers/{id}/invoices/summary` | Số hóa đơn và tổng tiền |
| POST | `/api/customers/{id}/invoices` | Thêm hóa đơn |
| PUT, DELETE | `/api/customers/{id}/invoices/{invoiceId}` | Sửa, xóa hóa đơn |
