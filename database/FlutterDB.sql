-- Tạo database cho bài tập. Chạy MỘT lần trên MySQL/MariaDB.
CREATE DATABASE FlutterDB CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE FlutterDB;

CREATE TABLE customer (
    id      INT AUTO_INCREMENT PRIMARY KEY,
    name    VARCHAR(100) NOT NULL,
    address VARCHAR(255),
    phone   VARCHAR(20)
);

CREATE TABLE invoice (
    id          INT AUTO_INCREMENT PRIMARY KEY,
    total       DECIMAL(15, 2) NOT NULL,
    payment     VARCHAR(50) NOT NULL,
    status      ENUM ('Sent', 'Paid', 'Canceled') NOT NULL,
    created     DATE NOT NULL,
    customer_id INT NOT NULL,
    CONSTRAINT fk_invoice_customer FOREIGN KEY (customer_id)
        REFERENCES customer (id) ON DELETE CASCADE
);

-- Dữ liệu mẫu
INSERT INTO customer (id, name, address, phone) VALUES
    (1, 'Nguyễn Văn An', '12 Lê Lợi, Quận 1, TP.HCM', '0901234567'),
    (2, 'Trần Thị Bình', '45 Trần Phú, Đà Nẵng', '0912345678'),
    (3, 'Lê Minh Cường', '78 Hai Bà Trưng, Hà Nội', '0987654321');

INSERT INTO invoice (total, payment, status, created, customer_id) VALUES
    (1500000, 'Tiền mặt',     'Paid',     '2026-10-05', 1),
    (2750000, 'Chuyển khoản', 'Sent',     '2026-11-20', 1),
    (320000,  'Thẻ',          'Canceled', '2026-12-01', 1),
    (980000,  'Tiền mặt',     'Paid',     '2026-12-10', 2);
