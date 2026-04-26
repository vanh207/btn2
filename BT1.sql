CREATE database MINI_MART;
USE MINI_MART;
CREATE TABLE customers (
    id            INT           PRIMARY KEY AUTO_INCREMENT,
    full_name     VARCHAR(100)  NOT NULL,
    phone         VARCHAR(15)   UNIQUE NOT NULL,
    address       VARCHAR(255),
    customer_type VARCHAR(10)   NOT NULL DEFAULT 'Normal'
                                CHECK (customer_type IN ('Normal', 'VIP'))
);

CREATE TABLE products (
    id            INT            PRIMARY KEY AUTO_INCREMENT,
    product_name  VARCHAR(150)   NOT NULL,
    category      VARCHAR(100)   NOT NULL,
    price         DECIMAL(10,2)  NOT NULL CHECK (price >= 0),
    stock         INT            NOT NULL DEFAULT 0 CHECK (stock >= 0)
);

CREATE TABLE orders (
    id          INT          PRIMARY KEY AUTO_INCREMENT,
    customer_id INT          NOT NULL,
    order_date  DATE         NOT NULL DEFAULT (CURRENT_DATE),
    status      VARCHAR(15)  NOT NULL DEFAULT 'completed'
                             CHECK (status IN ('completed', 'cancelled')),
    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_id) REFERENCES customers(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

CREATE TABLE order_details (
    id          INT            PRIMARY KEY AUTO_INCREMENT,
    order_id    INT            NOT NULL,
    product_id  INT            NOT NULL,
    quantity    INT            NOT NULL CHECK (quantity > 0),
    total_price DECIMAL(10,2)  NOT NULL CHECK (total_price >= 0),
    CONSTRAINT fk_od_order
        FOREIGN KEY (order_id)   REFERENCES orders(id)
        ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT fk_od_product
        FOREIGN KEY (product_id) REFERENCES products(id)
        ON DELETE RESTRICT ON UPDATE CASCADE
);

INSERT INTO customers (full_name, phone, address, customer_type) VALUES
('Nguyễn Văn An',    '0901234567', '12 Lê Lợi, Hà Nội',          'VIP'),
('Trần Thị Bích',    '0912345678', '34 Nguyễn Huệ, TP.HCM',      'VIP'),
('Hoàng Minh Khoa',  '0923456789', '56 Trần Phú, Đà Nẵng',       'Normal'),
('Võ Thị Hoa',       '0934567890', '78 Hai Bà Trưng, Cần Thơ',   'Normal'),
('Đinh Quang Sáng',  '0945678901', '90 Lý Thường Kiệt, Huế',     'Normal'),
('Lê Quốc Hùng',     '0956789012', '102 Bạch Đằng, Hải Phòng',   'Normal'), 
('Phạm Thị Lan',     '0967890123', '14 Điện Biên Phủ, Hà Nội',   'Normal');  

INSERT INTO products (product_name, category, price, stock) VALUES
('Gạo ST25 5kg',          'Thực phẩm', 120000,  50),  
('Mì tôm Hảo Hảo (thùng)','Thực phẩm',  95000, 120),  
('Nước mắm Phú Quốc 500ml','Thực phẩm', 35000,  60),  
('Nước suối Aquafina 500ml','Đồ uống',   7000,  200),  
('Coca-Cola lon 330ml',   'Đồ uống',    12000,  150),   
('Trà xanh 0° C 455ml',   'Đồ uống',    10000,  100),  
('Chổi lau nhà thông minh','Gia dụng',  85000,   30),  
('Nước rửa bát Sunlight 750ml','Gia dụng',32000,  70),
('Bóng đèn LED 9W',       'Gia dụng',  45000,    0);   

INSERT INTO orders (customer_id, order_date, status) VALUES
(1, '2025-04-01', 'completed'),   
(2, '2025-04-05', 'completed'),  
(3, '2025-04-10', 'cancelled'),   
(4, '2025-04-15', 'completed'),  
(5, '2025-04-20', 'completed'); 

INSERT INTO order_details (order_id, product_id, quantity, total_price) VALUES
(1, 1, 2,  240000),   
(1, 5, 6,   42000),   
(1, 8, 1,   85000),  
(2, 2, 3,  285000),   
(2, 6, 12, 144000),   
(2, 9, 2,   64000),   
(3, 3, 2,   96000),   
(3, 7, 4,   40000),   
(4, 4, 3,  105000),   
(4, 1, 1,  120000),   
(5, 2, 2,  190000),   
(5, 6, 6,   72000);   

UPDATE products
SET    stock = stock - 5
WHERE  id = 1;

SELECT
    id,
    product_name   AS "Tên sản phẩm",
    category       AS "Danh mục",
    price          AS "Đơn giá (đ)",
    stock          AS "Tồn kho"
FROM  products
WHERE category = 'Đồ uống'
  AND price BETWEEN 10000 AND 50000
  AND stock > 0
ORDER BY price;

SELECT
    id,
    full_name      AS "Họ tên",
    phone          AS "Số điện thoại",
    address        AS "Địa chỉ",
    customer_type  AS "Loại KH"
FROM  customers
WHERE full_name LIKE 'Nguyễn%'
   OR address   LIKE '%Hà Nội%'
ORDER BY full_name;

SELECT
    o.id           AS "Mã đơn",
    o.order_date   AS "Ngày mua",
    o.status       AS "Trạng thái",
    c.full_name    AS "Tên khách hàng"
FROM  orders    o
JOIN  customers c ON c.id = o.customer_id
ORDER BY o.order_date DESC;

SELECT
    c.full_name    AS "Tên khách hàng",
    o.order_date   AS "Ngày mua",
    p.product_name AS "Tên sản phẩm",
    od.quantity    AS "Số lượng",
    p.price        AS "Đơn giá (đ)"
FROM  order_details od
JOIN  orders    o  ON o.id  = od.order_id
JOIN  customers c  ON c.id  = o.customer_id
JOIN  products  p  ON p.id  = od.product_id
ORDER BY c.full_name, o.order_date, p.product_name;

SELECT
    id,
    full_name      AS "Họ tên",
    phone          AS "Số điện thoại",
    address        AS "Địa chỉ",
    customer_type  AS "Loại KH"
FROM  customers
WHERE id NOT IN (
    SELECT DISTINCT customer_id
    FROM   orders
)
ORDER BY id;