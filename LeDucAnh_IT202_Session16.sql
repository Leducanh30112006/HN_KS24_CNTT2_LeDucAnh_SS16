CREATE DATABASE quanlybanhang;
USE quanlybanhang;

-- 2.2 Viết câu lệnh tạo 5 bảng theo mô tả ở trên
CREATE TABLE Customers (
    customer_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_name VARCHAR(100) NOT NULL,
    phone VARCHAR(20) NOT NULL UNIQUE,
    address VARCHAR(255)
);

CREATE TABLE Products (
    product_id INT PRIMARY KEY AUTO_INCREMENT,
    product_name VARCHAR(100) NOT NULL UNIQUE,
    price DECIMAL(10,2) NOT NULL,
    quantity INT NOT NULL CHECK (quantity >= 0),
    category VARCHAR(50) NOT NULL
);

CREATE TABLE Employees (
    employee_id INT PRIMARY KEY AUTO_INCREMENT,
    employee_name VARCHAR(100) NOT NULL,
    birthday DATE,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(10,2) NOT NULL,
    revenue DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE Orders (
    order_id INT PRIMARY KEY AUTO_INCREMENT,
    customer_id INT,
    employee_id INT,
    order_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(10,2) DEFAULT 0,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id)
);

CREATE TABLE OrderDetails (
    order_detail_id INT PRIMARY KEY AUTO_INCREMENT,
    order_id INT,
    product_id INT,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- Câu 3 - Chỉnh sửa cấu trúc bảng
-- 3.1 Thêm cột email có kiểu dữ liệu varchar(100) not null unique vào bảng Customers
ALTER TABLE Customers 
ADD COLUMN email VARCHAR(100) NOT NULL UNIQUE;

-- 3.2 Xóa cột ngày sinh ra khỏi bảng Employees
ALTER TABLE Employees 
DROP COLUMN birthday;

-- PHẦN 2: TRUY VẤN DỮ LIỆU
-- Câu 4 - Chèn dữ liệu
INSERT INTO Customers (customer_name, phone, address, email) VALUES
('Nguyen Van A', '0901234567', 'Hanoi', 'vana@example.com'),
('Tran Thi B', '0902234567', 'HCMC', 'thib@example.com'),
('Le Van C', '0903234567', 'Danang', 'vanc@example.com'),
('Pham Thi D', '0904234567', 'Cantho', 'thid@example.com'),
('Hoang Van E', '0905234567', 'Hue', 'vane@example.com');

INSERT INTO Products (product_name, price, quantity, category) VALUES
('Laptop Dell XPS', 1500.00, 50, 'Electronics'),
('iPhone 15', 1200.00, 100, 'Electronics'),
('Samsung TV', 800.00, 30, 'Electronics'),
('Mechanical Keyboard', 100.00, 200, 'Accessories'),
('Gaming Mouse', 50.00, 150, 'Accessories');

INSERT INTO Employees (employee_name, position, salary, revenue) VALUES
('Nhan Vien 1', 'Sales', 1000.00, 0),
('Nhan Vien 2', 'Manager', 2000.00, 0),
('Nhan Vien 3', 'Sales', 1000.00, 0),
('Nhan Vien 4', 'Support', 800.00, 0),
('Nhan Vien 5', 'Sales', 1000.00, 0);

INSERT INTO Orders (customer_id, employee_id, order_date, total_amount) VALUES
(1, 1, NOW(), 0),
(2, 1, NOW(), 0),
(3, 2, '2023-12-01 10:00:00', 0),
(1, 3, NOW(), 0),
(4, 1, NOW(), 0);

INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price) VALUES
(1, 1, 1, 1500.00),
(1, 5, 2, 50.00),
(2, 2, 1, 1200.00),
(3, 3, 1, 800.00),
(4, 4, 5, 100.00);

-- Cập nhật lại total_amount cho bảng Orders (dữ liệu mẫu)
UPDATE Orders o
JOIN (
    SELECT order_id, SUM(quantity * unit_price) as total 
    FROM OrderDetails GROUP BY order_id
) od ON o.order_id = od.order_id
SET o.total_amount = od.total;

-- Câu 5 - Truy vấn cơ bản
-- 5.1 Lấy danh sách tất cả khách hàng từ bảng Customers
SELECT customer_id, customer_name, email, phone, address 
FROM Customers;

-- 5.2 Sửa thông tin của sản phẩm có product_id = 1
UPDATE Products 
SET product_name = 'Laptop Dell XPS', price = 99.99 
WHERE product_id = 1;

-- 5.3 Lấy thông tin những đơn đặt hàng
SELECT o.order_id, c.customer_name, e.employee_name, o.total_amount, o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Employees e ON o.employee_id = e.employee_id;

-- Câu 6 - Truy vấn đầy đủ
-- 6.1 Đếm số lượng đơn hàng của mỗi khách hàng
SELECT c.customer_id, c.customer_name, COUNT(o.order_id) as total_orders
FROM Customers c
LEFT JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name;

-- 6.2 Thống kê tổng doanh thu của từng nhân viên trong năm hiện tại
SELECT e.employee_id, e.employee_name, SUM(o.total_amount) as total_revenue
FROM Employees e
JOIN Orders o ON e.employee_id = o.employee_id
WHERE YEAR(o.order_date) = YEAR(CURDATE())
GROUP BY e.employee_id, e.employee_name;

-- 6.3 Thống kê những sản phẩm có số lượng đặt hàng lớn hơn 100 trong tháng hiện tại
SELECT p.product_id, p.product_name, SUM(od.quantity) as total_ordered
FROM Products p
JOIN OrderDetails od ON p.product_id = od.product_id
JOIN Orders o ON od.order_id = o.order_id
WHERE MONTH(o.order_date) = MONTH(CURDATE()) AND YEAR(o.order_date) = YEAR(CURDATE())
GROUP BY p.product_id, p.product_name
HAVING SUM(od.quantity) > 100 -- Lưu ý: Dữ liệu mẫu có thể không đủ >100
ORDER BY total_ordered DESC;

-- Câu 7 - Truy vấn nâng cao
-- 7.1 Lấy danh sách khách hàng chưa từng đặt hàng
SELECT customer_id, customer_name 
FROM Customers 
WHERE customer_id NOT IN (SELECT DISTINCT customer_id FROM Orders);

-- 7.2 Lấy danh sách sản phẩm có giá cao hơn giá trung bình của tất cả sản phẩm
SELECT * FROM Products 
WHERE price > (SELECT AVG(price) FROM Products);

-- 7.3 Tìm những khách hàng có mức chi tiêu cao nhất
SELECT c.customer_id, c.customer_name, SUM(o.total_amount) as total_spending
FROM Customers c
JOIN Orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING SUM(o.total_amount) = (
    SELECT MAX(total_spending)
    FROM (
        SELECT SUM(total_amount) as total_spending
        FROM Orders
        GROUP BY customer_id
    ) as subquery
);

-- Câu 8 - Tạo view
-- 8.1 Tạo view có tên view_order_list
CREATE OR REPLACE VIEW view_order_list AS
SELECT o.order_id, c.customer_name, e.employee_name, o.total_amount, o.order_date
FROM Orders o
JOIN Customers c ON o.customer_id = c.customer_id
JOIN Employees e ON o.employee_id = e.employee_id
ORDER BY o.order_date DESC;

-- 8.2 Tạo view có tên view_order_detail_product
CREATE OR REPLACE VIEW view_order_detail_product AS
SELECT od.order_detail_id, p.product_name, od.quantity, od.unit_price
FROM OrderDetails od
JOIN Products p ON od.product_id = p.product_id
ORDER BY od.quantity DESC;

-- Câu 9 - Tạo thủ tục lưu trữ
DELIMITER //

-- 9.1 Tạo thủ tục proc_insert_employee
CREATE PROCEDURE proc_insert_employee(
    IN p_name VARCHAR(100),
    IN p_position VARCHAR(50),
    IN p_salary DECIMAL(10,2),
    OUT p_new_id INT
)
BEGIN
    INSERT INTO Employees (employee_name, position, salary) 
    VALUES (p_name, p_position, p_salary);
    SET p_new_id = LAST_INSERT_ID();
END //

-- 9.2 Tạo thủ tục proc_get_orderdetails
CREATE PROCEDURE proc_get_orderdetails(IN p_order_id INT)
BEGIN
    SELECT * FROM OrderDetails WHERE order_id = p_order_id;
END //

-- 9.3 Tạo thủ tục proc_cal_total_amount_by_order
-- Yêu cầu: trả về số lượng loại sản phẩm
CREATE PROCEDURE proc_cal_total_amount_by_order(IN p_order_id INT)
BEGIN
    SELECT COUNT(product_id) as product_types_count 
    FROM OrderDetails 
    WHERE order_id = p_order_id;
END //

DELIMITER ;

-- Câu 10 - Tạo trigger
DELIMITER //
CREATE TRIGGER trigger_after_insert_order_details
AFTER INSERT ON OrderDetails
FOR EACH ROW
BEGIN
    DECLARE stock_quantity INT;
    
    -- Lấy số lượng tồn kho
    SELECT quantity INTO stock_quantity 
    FROM Products 
    WHERE product_id = NEW.product_id;
    
    -- Kiểm tra tồn kho
    IF stock_quantity < NEW.quantity THEN
        SIGNAL SQLSTATE '45000' 
        SET MESSAGE_TEXT = 'Số lượng sản phẩm trong kho không đủ';
    ELSE
        -- Cập nhật kho
        UPDATE Products 
        SET quantity = quantity - NEW.quantity 
        WHERE product_id = NEW.product_id;
    END IF;
END //
DELIMITER ;

-- Câu 11 - Quản lý transaction
-- Tạo thủ tục proc_insert_order_details với Transaction
DELIMITER //
CREATE PROCEDURE proc_insert_order_details(
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_price DECIMAL(10,2)
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        -- Gặp lỗi thì rollback
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        -- Thêm chi tiết đơn hàng (Trigger câu 10 sẽ tự check kho và update kho)
        INSERT INTO OrderDetails (order_id, product_id, quantity, unit_price)
        VALUES (p_order_id, p_product_id, p_quantity, p_price);
        
        -- Cập nhật tổng tiền đơn hàng
        UPDATE Orders 
        SET total_amount = total_amount + (p_quantity * p_price)
        WHERE order_id = p_order_id;
        
    COMMIT;
END //
DELIMITER ;