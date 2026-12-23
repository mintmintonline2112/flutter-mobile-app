-- Thêm dữ liệu mẫu để demo trang Tổng quan. Chỉ thêm mới, không sửa/xóa dữ liệu đang có.
-- Mỗi lần chạy sẽ thêm một bộ mới, nên chỉ chạy một lần.
USE FlutterDB;

INSERT INTO customer (name, address, phone) VALUES ('Phạm Thu Hà', '15 Nguyễn Huệ, Huế', '0935111222');
SET @c = LAST_INSERT_ID();
INSERT INTO invoice (total, payment, status, created, customer_id) VALUES
    (3200000, 'Chuyển khoản', 'Paid', CURDATE() - INTERVAL 5 MONTH, @c),
    (1850000, 'Thẻ',          'Paid', CURDATE() - INTERVAL 3 MONTH, @c),
    (2400000, 'Chuyển khoản', 'Sent', CURDATE() - INTERVAL 3 DAY,   @c);

INSERT INTO customer (name, address, phone) VALUES ('Hoàng Đức Long', '9 Lạch Tray, Hải Phòng', '0946333444');
SET @c = LAST_INSERT_ID();
INSERT INTO invoice (total, payment, status, created, customer_id) VALUES
    (4100000, 'Chuyển khoản', 'Paid',     CURDATE() - INTERVAL 4 MONTH, @c),
    (2650000, 'Tiền mặt',     'Paid',     CURDATE() - INTERVAL 1 MONTH, @c),
    (900000,  'Thẻ',          'Canceled', CURDATE() - INTERVAL 1 MONTH, @c);

INSERT INTO customer (name, address, phone) VALUES ('Võ Ngọc Mai', '30 Hòa Bình, Cần Thơ', '0977555666');
SET @c = LAST_INSERT_ID();
INSERT INTO invoice (total, payment, status, created, customer_id) VALUES
    (1250000, 'Tiền mặt',     'Paid', CURDATE() - INTERVAL 2 MONTH, @c),
    (3600000, 'Chuyển khoản', 'Paid', CURDATE(),                    @c),
    (700000,  'Thẻ',          'Sent', CURDATE() - INTERVAL 1 DAY,   @c);
