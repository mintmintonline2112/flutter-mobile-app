-- Bảng cho các tính năng làm thêm: chi tiết sản phẩm, hạn thanh toán và đăng nhập.
-- Chạy sau FlutterDB.sql. Không sửa hai bảng của đề, chạy lại nhiều lần cũng không sao.
USE FlutterDB;

CREATE TABLE IF NOT EXISTS invoice_item (
    invoice_id INT NOT NULL,
    line_no    INT NOT NULL,
    name       VARCHAR(150) NOT NULL,
    quantity   INT NOT NULL,
    unit_price DECIMAL(15, 2) NOT NULL,
    PRIMARY KEY (invoice_id, line_no),
    CONSTRAINT fk_item_invoice FOREIGN KEY (invoice_id)
        REFERENCES invoice (id) ON DELETE CASCADE
);

-- Hóa đơn không có dòng ở đây thì hạn mặc định là 7 ngày sau ngày tạo
CREATE TABLE IF NOT EXISTS invoice_due (
    invoice_id INT PRIMARY KEY,
    due_date   DATE,
    CONSTRAINT fk_due_invoice FOREIGN KEY (invoice_id)
        REFERENCES invoice (id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS app_user (
    id            INT AUTO_INCREMENT PRIMARY KEY,
    username      VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(100) NOT NULL
);

-- Chỉ lưu mã băm của token, lộ database cũng không dùng được để đăng nhập
CREATE TABLE IF NOT EXISTS auth_token (
    token_hash VARCHAR(64) PRIMARY KEY,
    user_id    INT NOT NULL,
    expires_at DATETIME(6) NOT NULL,
    CONSTRAINT fk_token_user FOREIGN KEY (user_id)
        REFERENCES app_user (id) ON DELETE CASCADE
);

-- Tài khoản demo: admin@gmail.com / admin#123 (cột password_hash là mã băm bcrypt).
-- Chỉ thêm khi chưa có tài khoản nào, nên chạy lại file không tạo lại tài khoản đã đổi.
INSERT INTO app_user (username, password_hash)
SELECT 'admin@gmail.com', '$2a$10$tD/WQNptfteMQiT/dw4d0uSqXud0DYS.L7Rc8tVJyjY8LhGYHm0T2'
WHERE NOT EXISTS (SELECT 1 FROM app_user);
