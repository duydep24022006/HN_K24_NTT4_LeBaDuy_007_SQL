
DROP DATABASE IF EXISTS HN_K24_NTT4_LeBaDuy_007;
CREATE DATABASE HN_K24_NTT4_LeBaDuy_007;
USE HN_K24_NTT4_LeBaDuy_007;

-- PHẦN 1: TẠO BẢNG (DDL)
-- 1. Tạo bảng (15 điểm) Tạo 4 bảng Category, Product, Order, Order_detail với cấu trúc và kiểu dữ liệu hợp lý. Đảm bảo có các khóa chính (PK) và khóa ngoại (FK) để liên kết các bảng.
DROP TABLE IF EXISTS Order_detail;
DROP TABLE IF EXISTS `Order`;
DROP TABLE IF EXISTS Product;
DROP TABLE IF EXISTS Category;

CREATE TABLE Category (
    category_id   VARCHAR(10) PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description   VARCHAR(255)
);


CREATE TABLE Product (
    product_id   VARCHAR(10) PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    price        DECIMAL(10,2) NOT NULL CHECK (price > 0),
    status       ENUM('Available','Out of Stock') NOT NULL DEFAULT 'Available',
    category_id  VARCHAR(10) NOT NULL,
    CONSTRAINT fk_product_category
        FOREIGN KEY (category_id) REFERENCES Category(category_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

CREATE TABLE `Order` (
    order_id       INT PRIMARY KEY,
    order_date     DATETIME NOT NULL,
    total_amount   DECIMAL(10,2) NOT NULL CHECK (total_amount >= 0),
    customer_name  VARCHAR(100) NOT NULL
);

CREATE TABLE Order_detail (
    detail_id INT PRIMARY KEY,
    order_id  INT NOT NULL,
    product_id VARCHAR(10) NOT NULL,
    quantity  INT NOT NULL DEFAULT 1,
    subtotal  DECIMAL(10,2) NOT NULL CHECK (subtotal >= 0),

    CONSTRAINT fk_detail_order
        FOREIGN KEY (order_id) REFERENCES `Order`(order_id)
        ON UPDATE CASCADE
        ON DELETE CASCADE,

    CONSTRAINT fk_detail_product
        FOREIGN KEY (product_id) REFERENCES Product(product_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- PHẦN 1: CHÈN DỮ LIỆU (DML)
-- 2.  Chèn dữ liệu (10 điểm) Thêm dữ liệu vào 4 bảng đã tạo:
-- 2.1) Category
INSERT INTO Category (category_id, category_name, description) VALUES
('C01', 'Coffee',      'All types of coffee beans and brews'),
('C02', 'Tea & Fruit', 'Fresh fruit juices and tea'),
('C03', 'Bakery',      'Cakes and pastries');

-- 2.2) Product
INSERT INTO Product (product_id, product_name, price, status, category_id) VALUES
('P001', 'Espresso',      35000.00, 'Available',    'C01'),
('P002', 'Matcha Latte',  45000.00, 'Available',    'C02'),
('P003', 'Tiramisu',      55000.00, 'Available',    'C03'),
('P004', 'Cold Brew',     50000.00, 'Out of Stock', 'C01'),
('E005', 'Croissant',     30000.00, 'Available',    'C03');

-- 2.3) Order
INSERT INTO `Order` (order_id, order_date, total_amount, customer_name) VALUES
(1, '2025-01-01 08:30:00',  80000.00, 'Mr. An'),
(2, '2025-01-01 09:15:00',  45000.00, 'Ms. Hoa'),
(3, '2025-01-02 14:00:00', 140000.00, 'Mr. Binh'),
(4, '2025-01-03 10:00:00',  35000.00, 'Anonymous'),
(5, '2025-01-03 11:20:00',  90000.00, 'Ms. Lan');

-- 2.4) Order_detail
INSERT INTO Order_detail (detail_id, order_id, product_id, quantity, subtotal) VALUES
(1, 1, 'P001', 0,  35000.00),
(2, 1, 'P002', 1,  45000.00),
(3, 3, 'P003', 2, 110000.00),
(4, 3, 'E005', 1,  30000.00),
(5, 5, 'P002', 2,  90000.00),
(6, 2, 'P002', 1,  45000.00),
(7, 4, 'P001', 1,  35000.00);

-- 3. Chuyển trạng thái (status) của sản phẩm 'Cold Brew' sang 'Available'.(5 điểm)
UPDATE Product
SET status = 'Available'
WHERE product_name = 'Cold Brew';

-- 4. Tăng giá bán (price) thêm 10% cho tất cả các sản phẩm thuộc danh mục 'Bakery' (mã 'C03').(5 điểm)
UPDATE Product
SET price = price * 1.10
WHERE category_id = 'C03';

-- 5. Xóa các chi tiết đơn hàng (order_details) có số lượng  bằng 0 hoặc nhỏ hơn .(5 điểm)
DELETE FROM Order_detail
WHERE quantity = 0 and detail_id>0;

-- PHẦN 2: TRUY VẤN CƠ BẢN

-- 6. Liệt kê product_id, product_name, price của các sản phẩm có giá từ 40,000 trở lên và đang còn hàng (Available).(5 điểm)
SELECT product_id, product_name, price
FROM Product
WHERE price >= 40000
  AND status = 'Available';

-- 7. Lấy thông tin order_id, order_date, customer_name của các khách hàng có tên bắt đầu bằng chữ 'M'.(5 điểm)
SELECT order_id, order_date, customer_name
FROM `Order`
WHERE customer_name LIKE 'M%';

-- 8. Hiển thị danh sách sản phẩm gồm: product_name, price. Sắp xếp theo giá giảm dần.(5 điểm)
SELECT product_name, price
FROM Product
ORDER BY price DESC;

-- 9. Lấy 3 đơn hàng mới nhất (dựa vào order_date).(5 điểm)
SELECT order_id, order_date, total_amount, customer_name
FROM `Order`
ORDER BY order_date DESC
LIMIT 3;

-- 10. Hiển thị danh sách sản phẩm, bỏ qua 2 sản phẩm đầu tiên và lấy 3 sản phẩm tiếp theo.(5 điểm)
SELECT product_id, product_name, price, status, category_id
FROM Product
ORDER BY product_id
LIMIT 3 OFFSET 2;

-- PHẦN 3: TRUY VẤN NÂNG CAO
-- 11. Hiển thị product_name, price và tên danh mục (category_name) của từng sản phẩm.(5 điểm)
SELECT p.product_name, p.price, c.category_name
FROM Product p
JOIN Category c ON c.category_id = p.category_id;

-- 12. Liệt kê tất cả danh mục và các sản phẩm thuộc danh mục đó. Hiển thị cả những danh mục chưa có sản phẩm nào.(5 điểm)
SELECT c.category_id, c.category_name, p.product_id, p.product_name, p.price, p.status
FROM Category c
LEFT JOIN Product p ON p.category_id = c.category_id
ORDER BY c.category_id, p.product_id;

-- 13. Tính tổng doanh thu của quán theo từng ngày. (5 điểm)
SELECT DATE(order_date) AS order_day,
       SUM(total_amount) AS total_revenue
FROM `Order`
GROUP BY DATE(order_date)
ORDER BY order_day;

-- 14. Thống kê những đơn hàng (order_id) có từ 2 loại sản phẩm khác nhau trở lên trong order_detail.(5 điểm)
SELECT od.order_id
FROM Order_detail od
GROUP BY od.order_id
HAVING COUNT(DISTINCT od.product_id) >= 2;

-- 15. Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm trong quán.(5 điểm)
SELECT product_id, product_name, price
FROM Product
WHERE price > (SELECT AVG(price) FROM Product);

-- 16. Hiển thị tên các khách hàng đã từng mua sản phẩm 'Matcha Latte'.(5 điểm)
SELECT DISTINCT o.customer_name
FROM `Order` o
JOIN Order_detail od ON od.order_id = o.order_id
JOIN Product p ON p.product_id = od.product_id
WHERE p.product_name = 'Matcha Latte';

-- 17. Hiển thị bảng thông tin về đơn hàng gồm: order_id, order_date, product_name, quantity, subtotal. (5 điểm)
SELECT o.order_id, o.order_date, p.product_name, od.quantity, od.subtotal
FROM `Order` o
JOIN Order_detail od ON od.order_id = o.order_id
JOIN Product p ON p.product_id = od.product_id
ORDER BY o.order_date, o.order_id, od.detail_id;
