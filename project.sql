DROP DATABASE IF EXISTS online_retail_db;
CREATE DATABASE online_retail_db;
USE online_retail_db;
-- CREATE DATABASE IF NOT EXISTS online_retail_db;

USE online_retail_db;

-- 1. Customers
CREATE TABLE customers (
    customer_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(254) NOT NULL UNIQUE,
    phone VARCHAR(20),
    password_hash VARCHAR(255) NOT NULL,
    registration_date DATETIME NOT NULL,
    account_status VARCHAR(20) NOT NULL,
    CHECK (account_status IN ('Active', 'Suspended', 'Closed'))
);

-- 2. Addresses
CREATE TABLE addresses (
    address_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    address_line VARCHAR(255) NOT NULL,
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100) NOT NULL,
    postal_code VARCHAR(20) NOT NULL,
    country VARCHAR(80) NOT NULL,
    address_type VARCHAR(10) NOT NULL,
    CHECK (address_type IN ('Shipping', 'Billing')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

-- 3. Categories
CREATE TABLE categories (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    category_description TEXT
);

-- 4. Products
CREATE TABLE products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    description TEXT,
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    brand VARCHAR(100),
    product_status VARCHAR(20) NOT NULL,
    CHECK (product_status IN ('Active', 'Inactive', 'Discontinued')),
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
);

-- 5. Suppliers
CREATE TABLE suppliers (
    supplier_id INT AUTO_INCREMENT PRIMARY KEY,
    supplier_name VARCHAR(150) NOT NULL,
    contact_person VARCHAR(100),
    email VARCHAR(254),
    phone VARCHAR(20),
    supplier_address VARCHAR(255),
    supplier_status VARCHAR(10) NOT NULL,
    CHECK (supplier_status IN ('Active', 'Inactive'))
);

-- 6. Supplier_Product (M:N Junction Table)
CREATE TABLE supplier_product (
    supplier_id INT NOT NULL,
    product_id INT NOT NULL,
    supply_price DECIMAL(10,2) NOT NULL CHECK (supply_price >= 0),
    lead_time_days INT NOT NULL CHECK (lead_time_days >= 0),
    minimum_order_quantity INT NOT NULL CHECK (minimum_order_quantity > 0),
    PRIMARY KEY (supplier_id, product_id),
    FOREIGN KEY (supplier_id) REFERENCES suppliers(supplier_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 7. Orders
CREATE TABLE orders (
    order_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date DATETIME NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    billing_address_id INT NOT NULL,
    shipping_address_id INT NOT NULL,
    total_amount DECIMAL(12,2) DEFAULT 0.00,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (billing_address_id) REFERENCES addresses(address_id),
    FOREIGN KEY (shipping_address_id) REFERENCES addresses(address_id)
);

-- 8. Order_Items (Weak Entity)
CREATE TABLE order_items (
    order_id INT NOT NULL,
    item_sequence INT NOT NULL CHECK (item_sequence > 0),
    product_id INT NOT NULL,
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL CHECK (unit_price >= 0),
    discount DECIMAL(5,2) NOT NULL DEFAULT 0 CHECK (discount >= 0 AND discount <= 100),
    line_total DECIMAL(12,2),
    PRIMARY KEY (order_id, item_sequence),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 9. Payments
CREATE TABLE payments (
    payment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_date DATETIME,
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    payment_method VARCHAR(30) NOT NULL,
    payment_status VARCHAR(20) NOT NULL,
    transaction_reference VARCHAR(100) UNIQUE,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 10. Shipments
CREATE TABLE shipments (
    shipment_id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    shipment_date DATETIME,
    expected_delivery_date DATE,
    actual_delivery_date DATE,
    tracking_number VARCHAR(100) UNIQUE,
    shipment_status VARCHAR(20) NOT NULL,
    courier_name VARCHAR(100),
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- 11. Reviews
CREATE TABLE reviews (
    review_id INT AUTO_INCREMENT PRIMARY KEY,
    customer_id INT NOT NULL,
    product_id INT NOT NULL,
    rating TINYINT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    review_text TEXT,
    review_date DATETIME NOT NULL,
    review_status VARCHAR(20) NOT NULL,
    CHECK (review_status IN ('Published', 'Hidden', 'Removed')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

-- 12. Audit Table (Required for Phase 4 Trigger 2)
CREATE TABLE IF NOT EXISTS price_stock_audit (
    audit_id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    old_stock INT,
    new_stock INT,
    changed_by VARCHAR(100),
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
INSERT INTO customers (customer_id, full_name, email, phone, password_hash, registration_date, account_status) VALUES
(1, 'Aarav Sharma', 'aarav@example.com', '9876500011', 'demo_hash_1', '2026-11-01 10:00:00', 'Active'),
(2, 'Meera Kaur', 'meera@example.com', '9876500022', 'demo_hash_2', '2026-11-02 11:30:00', 'Active');

INSERT INTO addresses (address_id, customer_id, address_line, city, state, postal_code, country, address_type) VALUES
(1, 1, '12 Green Avenue', 'Chandigarh', 'Chandigarh', '160001', 'India', 'Billing'),
(2, 1, '12 Green Avenue', 'Chandigarh', 'Chandigarh', '160001', 'India', 'Shipping'),
(3, 2, '18 Lake Road', 'Mohali', 'Punjab', '160062', 'India', 'Billing');

INSERT INTO categories (category_id, category_name, category_description) VALUES
(1, 'Electronics', 'Electronic devices and accessories'),
(2, 'Books', 'Books and study material');

INSERT INTO products (product_id, category_id, product_name, description, unit_price, stock_quantity, brand, product_status) VALUES
(1, 1, 'Wireless Mouse', 'Wireless optical mouse', 799.00, 40, 'TechOne', 'Active'),
(2, 2, 'DBMS Fundamentals', 'Introductory database textbook', 550.00, 25, 'LearnPress', 'Active'),
(3, 1, 'Mechanical Keyboard', 'RGB mechanical keyboard', 1200.00, 3, 'KeyPro', 'Active'),
(4, 1, 'USB Hub', '4-port USB 3.0 hub', 450.00, 0, 'TechOne', 'Active');

INSERT INTO suppliers (supplier_id, supplier_name, contact_person, email, phone, supplier_address, supplier_status) VALUES
(1, 'North Supplies', 'Rohan Mehta', 'sales@north.example', '9876500033', 'Industrial Area, Chandigarh', 'Active');

INSERT INTO supplier_product (supplier_id, product_id, supply_price, lead_time_days, minimum_order_quantity) VALUES
(1, 1, 520.00, 4, 5),
(1, 2, 360.00, 6, 3);

INSERT INTO orders (order_id, customer_id, order_date, order_status, billing_address_id, shipping_address_id, total_amount) VALUES
(1, 1, '2026-11-10 12:15:00', 'Confirmed', 1, 2, 1819.10),
(2, 2, '2026-11-12 14:00:00', 'Pending', 3, 3, 550.00),
(3, 1, '2026-11-05 09:00:00', 'Delivered', 1, 2, 1200.00);

INSERT INTO order_items (order_id, item_sequence, product_id, quantity, unit_price, discount, line_total) VALUES
(1, 1, 1, 2, 799.00, 10.00, 1438.20),
(1, 2, 2, 1, 550.00, 0.00, 550.00),
(2, 1, 2, 1, 550.00, 0.00, 550.00),
(3, 1, 3, 1, 1200.00, 0.00, 1200.00);

INSERT INTO payments (payment_id, order_id, payment_date, amount, payment_method, payment_status, transaction_reference) VALUES
(1, 1, '2026-11-10 12:20:00', 1819.10, 'UPI', 'Successful', 'TXN-10001'),
(2, 2, '2026-11-12 14:05:00', 550.00, 'Card', 'Successful', 'TXN-10002');

INSERT INTO shipments (shipment_id, order_id, shipment_date, expected_delivery_date, tracking_number, shipment_status, courier_name) VALUES
(1, 1, '2026-11-11 09:00:00', '2026-11-15', 'TRK-10001', 'In Transit', 'BlueDart');

INSERT INTO reviews (review_id, customer_id, product_id, rating, review_text, review_date, review_status) VALUES
(1, 1, 1, 5, 'Great wireless mouse, smooth tracking.', '2026-11-16 10:00:00', 'Published');
-- 8.1 Check all tables
SHOW TABLES;

-- Check composite PK structures (for screenshots)
DESCRIBE order_items;
DESCRIBE supplier_product;

-- 8.2 Display all customers
SELECT customer_id, full_name, email, account_status FROM customers;

-- 8.3 Products with category names
SELECT p.product_id, p.product_name, c.category_name, p.unit_price, p.stock_quantity
FROM products p
JOIN categories c ON p.category_id = c.category_id;

-- 8.4 Suppliers and products they supply
SELECT s.supplier_name, p.product_name, sp.supply_price, sp.lead_time_days
FROM supplier_product sp
JOIN suppliers s ON sp.supplier_id = s.supplier_id
JOIN products p ON sp.product_id = p.product_id;

-- 8.5 Orders with customer names
SELECT o.order_id, c.full_name, o.order_date, o.order_status
FROM orders o
JOIN customers c ON o.customer_id = c.customer_id;

-- 8.6 Order items with product details & line total
SELECT oi.order_id, oi.item_sequence, p.product_name,
       oi.quantity, oi.unit_price, oi.discount,
       ROUND(oi.quantity * oi.unit_price * (1 - oi.discount / 100), 2) AS line_total
FROM order_items oi
JOIN products p ON oi.product_id = p.product_id;

-- 8.7 Total amount of each order
SELECT order_id,
       ROUND(SUM(quantity * unit_price * (1 - discount / 100)), 2) AS total_amount
FROM order_items
GROUP BY order_id;

-- 8.8 Payments and shipments for each order
SELECT o.order_id, pay.payment_status, pay.amount, sh.tracking_number, sh.shipment_status
FROM orders o
LEFT JOIN payments pay ON o.order_id = pay.order_id
LEFT JOIN shipments sh ON o.order_id = sh.order_id;

-- 8.9 Reviews with customer and product names
SELECT r.review_id, c.full_name, p.product_name, r.rating, r.review_text, r.review_status
FROM reviews r
JOIN customers c ON r.customer_id = c.customer_id
JOIN products p ON r.product_id = p.product_id;

-- 8.10 Count products in each category
SELECT c.category_name, COUNT(p.product_id) AS product_count
FROM categories c
LEFT JOIN products p ON c.category_id = p.category_id
GROUP BY c.category_id, c.category_name;

-- 8.11 Verify order item foreign-key relationship
SELECT oi.order_id, oi.item_sequence, o.customer_id, oi.product_id
FROM order_items oi
JOIN orders o ON oi.order_id = o.order_id;
DELIMITER //
CREATE PROCEDURE sp_flag_low_stock_products(
    IN p_threshold INT,
    OUT p_deactivated_count INT,
    OUT p_low_stock_report TEXT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_prod_id INT;
    DECLARE v_prod_name VARCHAR(150);
    DECLARE v_stock INT;

    DECLARE cur_products CURSOR FOR
        SELECT product_id, product_name, stock_quantity
        FROM products
        WHERE product_status = 'Active';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_low_stock_report = 'ERROR: Exception occurred during product stock scan.';
    END;

    IF p_threshold IS NULL OR p_threshold < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Stock threshold must be a non-negative integer.';
    END IF;

    SET p_deactivated_count = 0;
    SET p_low_stock_report = '';

    START TRANSACTION;
    OPEN cur_products;

    read_loop: LOOP
        FETCH cur_products INTO v_prod_id, v_prod_name, v_stock;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        IF v_stock = 0 THEN
            UPDATE products SET product_status = 'Inactive' WHERE product_id = v_prod_id;
            SET p_deactivated_count = p_deactivated_count + 1;
            SET p_low_stock_report = CONCAT(p_low_stock_report, '[INACTIVE] ID:', v_prod_id, ' (', v_prod_name, '); ');
        ELSEIF v_stock <= p_threshold THEN
            SET p_low_stock_report = CONCAT(p_low_stock_report, '[LOW:', v_stock, '] ID:', v_prod_id, ' (', v_prod_name, '); ');
        END IF;
    END LOOP;

    CLOSE cur_products;
    COMMIT;
END //
DELIMITER ;

-- Run & Check:
CALL sp_flag_low_stock_products(5, @deactivated, @report);
SELECT @deactivated AS Products_Deactivated, @report AS Inventory_Audit_Summary;
DELIMITER //
CREATE PROCEDURE sp_reconcile_pending_orders(
    OUT p_confirmed_orders INT,
    OUT p_unpaid_orders INT
)
BEGIN
    DECLARE v_done INT DEFAULT 0;
    DECLARE v_order_id INT;
    DECLARE v_total_amt DECIMAL(12,2);
    DECLARE v_paid_amt DECIMAL(12,2);

    DECLARE cur_pending CURSOR FOR
        SELECT order_id, total_amount
        FROM orders
        WHERE order_status = 'Pending';

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_confirmed_orders = -1;
        SET p_unpaid_orders = -1;
    END;

    SET p_confirmed_orders = 0;
    SET p_unpaid_orders = 0;

    START TRANSACTION;
    OPEN cur_pending;

    reconcile_loop: LOOP
        FETCH cur_pending INTO v_order_id, v_total_amt;
        IF v_done = 1 THEN
            LEAVE reconcile_loop;
        END IF;

        SELECT IFNULL(SUM(amount), 0.00) INTO v_paid_amt
        FROM payments
        WHERE order_id = v_order_id AND payment_status = 'Successful';

        IF v_paid_amt >= v_total_amt AND v_total_amt > 0 THEN
            UPDATE orders SET order_status = 'Confirmed' WHERE order_id = v_order_id;
            SET p_confirmed_orders = p_confirmed_orders + 1;
        ELSE
            SET p_unpaid_orders = p_unpaid_orders + 1;
        END IF;
    END LOOP;

    CLOSE cur_pending;
    COMMIT;
END //
DELIMITER ;

-- Run & Check:
CALL sp_reconcile_pending_orders(@confirmed, @still_pending);
SELECT @confirmed AS Newly_Confirmed_Orders, @still_pending AS Awaiting_Payment;
DELIMITER //
CREATE PROCEDURE sp_place_order_item(
    IN p_order_id INT,
    IN p_product_id INT,
    IN p_quantity INT,
    IN p_discount DECIMAL(5,2),
    OUT p_new_order_total DECIMAL(12,2),
    OUT p_status_msg VARCHAR(150)
)
BEGIN
    DECLARE v_unit_price DECIMAL(10,2);
    DECLARE v_stock INT;
    DECLARE v_prod_status VARCHAR(20);
    DECLARE v_next_seq INT;
    DECLARE v_line_total DECIMAL(12,2);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_order_total = 0.00;
        SET p_status_msg = 'Transaction Failed: Invalid Order/Product ID or constraint error.';
    END;

    IF p_quantity <= 0 OR p_discount < 0 OR p_discount > 100 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Invalid quantity or discount percentage (must be 0-100).';
    END IF;

    START TRANSACTION;

    SELECT unit_price, stock_quantity, product_status
    INTO v_unit_price, v_stock, v_prod_status
    FROM products
    WHERE product_id = p_product_id
    FOR UPDATE;

    IF v_prod_status <> 'Active' THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Selected product is not active for sale.';
    END IF;

    IF v_stock < p_quantity THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Insufficient stock available for requested quantity.';
    END IF;

    SELECT IFNULL(MAX(item_sequence), 0) + 1 INTO v_next_seq
    FROM order_items
    WHERE order_id = p_order_id;

    SET v_line_total = ROUND((v_unit_price * p_quantity) * (1 - p_discount / 100), 2);

    INSERT INTO order_items (order_id, item_sequence, product_id, quantity, unit_price, discount, line_total)
    VALUES (p_order_id, v_next_seq, p_product_id, p_quantity, v_unit_price, p_discount, v_line_total);

    UPDATE products SET stock_quantity = stock_quantity - p_quantity WHERE product_id = p_product_id;

    SELECT IFNULL(SUM(line_total), 0.00) INTO p_new_order_total
    FROM order_items WHERE order_id = p_order_id;

    UPDATE orders SET total_amount = p_new_order_total WHERE order_id = p_order_id;

    COMMIT;
    SET p_status_msg = CONCAT('Success: Item sequence ', v_next_seq, ' added to Order ', p_order_id);
END //
DELIMITER ;

-- Run & Check:
CALL sp_place_order_item(1, 1, 2, 10.00, @updated_total, @msg);
SELECT @updated_total AS Order_Total, @msg AS Execution_Status;
DELIMITER //
CREATE PROCEDURE sp_process_order_refund(
    IN p_order_id INT,
    INOUT p_refund_amount DECIMAL(12,2),
    OUT p_result VARCHAR(150)
)
BEGIN
    DECLARE v_order_status VARCHAR(20);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_refund_amount = 0.00;
        SET p_result = 'ERROR: Refund processing failed and transaction was rolled back.';
    END;

    START TRANSACTION;

    SELECT order_status INTO v_order_status
    FROM orders
    WHERE order_id = p_order_id
    FOR UPDATE;

    IF v_order_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order ID does not exist.';
    END IF;

    IF v_order_status IN ('Delivered', 'Cancelled', 'Returned') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Order cannot be cancelled in its current lifecycle status.';
    END IF;

    UPDATE products p
    JOIN order_items oi ON p.product_id = oi.product_id
    SET p.stock_quantity = p.stock_quantity + oi.quantity
    WHERE oi.order_id = p_order_id;

    SELECT IFNULL(SUM(amount), 0.00) INTO p_refund_amount
    FROM payments
    WHERE order_id = p_order_id AND payment_status = 'Successful';

    UPDATE payments SET payment_status = 'Refunded'
    WHERE order_id = p_order_id AND payment_status = 'Successful';

    UPDATE orders SET order_status = 'Cancelled'
    WHERE order_id = p_order_id;

    COMMIT;
    SET p_result = CONCAT('Order ', p_order_id, ' cancelled. Refunded INR ', p_refund_amount);
END //
DELIMITER ;

-- Run & Check:
SET @refund = 0.00;
CALL sp_process_order_refund(2, @refund, @status);
SELECT @refund AS Amount_Refunded, @status AS Refund_Summary;	
DELIMITER //
CREATE FUNCTION fn_calculate_line_total(
    p_unit_price DECIMAL(10,2),
    p_quantity INT,
    p_discount_pct DECIMAL(5,2)
)
RETURNS DECIMAL(12,2)
DETERMINISTIC
NO SQL
BEGIN
    DECLARE v_gross DECIMAL(12,2);
    DECLARE v_net DECIMAL(12,2);

    IF p_unit_price < 0 OR p_quantity <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Unit price must be non-negative and quantity must exceed zero.';
    END IF;

    IF p_discount_pct < 0 OR p_discount_pct > 100 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Discount percentage must be between 0 and 100.';
    END IF;

    SET v_gross = p_unit_price * p_quantity;
    SET v_net = ROUND(v_gross - (v_gross * (p_discount_pct / 100)), 2);
    RETURN v_net;
END //
DELIMITER ;

-- Run & Check:
SELECT order_id, item_sequence, unit_price, quantity, discount,
       fn_calculate_line_total(unit_price, quantity, discount) AS Verified_Line_Total
FROM order_items
WHERE order_id = 1;
DELIMITER //
CREATE FUNCTION fn_check_verified_buyer(
    p_customer_id INT,
    p_product_id INT
)
RETURNS TINYINT(1)
READS SQL DATA
BEGIN
    DECLARE v_purchase_count INT DEFAULT 0;

    IF p_customer_id IS NULL OR p_product_id IS NULL THEN
        RETURN 0;
    END IF;

    SELECT COUNT(*) INTO v_purchase_count
    FROM orders o
    JOIN order_items oi ON o.order_id = oi.order_id
    WHERE o.customer_id = p_customer_id
      AND oi.product_id = p_product_id
      AND o.order_status = 'Delivered';

    IF v_purchase_count > 0 THEN
        RETURN 1;
    ELSE
        RETURN 0;
    END IF;
END //
DELIMITER ;

-- Run & Check:
SELECT customer_id, full_name,
       fn_check_verified_buyer(customer_id, 3) AS Can_Review_Product_3
FROM customers
WHERE customer_id IN (1, 2);
DELIMITER //
CREATE TRIGGER trg_before_review_insert
BEFORE INSERT ON reviews
FOR EACH ROW
BEGIN
    IF NEW.rating < 1 OR NEW.rating > 5 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Review Rejected: Rating must be an integer between 1 and 5.';
    END IF;

    IF fn_check_verified_buyer(NEW.customer_id, NEW.product_id) = 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Review Rejected: Only customers with a delivered purchase of this product may submit a review.';
    END IF;

    IF NEW.review_date IS NULL THEN
        SET NEW.review_date = NOW();
    END IF;

    IF NEW.review_status IS NULL THEN
        SET NEW.review_status = 'Published';
    END IF;
END //
DELIMITER ;

-- Run & Check (Valid review by Customer 1 who got Product 3 delivered):
INSERT INTO reviews (customer_id, product_id, rating, review_text)
VALUES (1, 3, 5, 'Excellent build quality and fast delivery.');

-- Invalid test (Customer 2 never bought Product 3 -> will throw Error 1644):
-- INSERT INTO reviews (customer_id, product_id, rating, review_text) VALUES (2, 3, 4, 'Fake review!');
DELIMITER //
CREATE TRIGGER trg_after_product_update
AFTER UPDATE ON products
FOR EACH ROW
BEGIN
    IF NEW.unit_price < 0 OR NEW.stock_quantity < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Audit Guard: Negative price or stock quantity detected.';
    END IF;

    IF OLD.unit_price <> NEW.unit_price OR OLD.stock_quantity <> NEW.stock_quantity THEN
        INSERT INTO price_stock_audit (product_id, old_price, new_price, old_stock, new_stock, changed_by)
        VALUES (NEW.product_id, OLD.unit_price, NEW.unit_price, OLD.stock_quantity, NEW.stock_quantity, CURRENT_USER());
    END IF;
END //
DELIMITER ;

-- Run & Check:
UPDATE products SET unit_price = 1350.00, stock_quantity = 25 WHERE product_id = 3;
SELECT * FROM price_stock_audit WHERE product_id = 3;