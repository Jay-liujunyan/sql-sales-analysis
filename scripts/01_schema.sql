-- ========================================
-- 商品销售数据库 Schema
-- 业务场景：零售电商平台
-- 包含 5 张表：customers, categories, products, orders, order_items
-- ========================================

CREATE DATABASE IF NOT EXISTS sales_analysis
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

USE sales_analysis;

-- ----------------------------
-- 1. 客户表
-- ----------------------------
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS customers;

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY AUTO_INCREMENT,
    name          VARCHAR(50)    NOT NULL,
    gender        ENUM('男', '女') NOT NULL,
    age           INT            NOT NULL,
    city          VARCHAR(30)    NOT NULL,
    registration_date DATE       NOT NULL,
    membership    ENUM('普通', '银卡', '金卡', '钻石') DEFAULT '普通',
    INDEX idx_city (city),
    INDEX idx_membership (membership)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- 2. 商品品类表
-- ----------------------------
CREATE TABLE categories (
    category_id   INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(30)    NOT NULL,
    description   VARCHAR(100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- 3. 商品表
-- ----------------------------
CREATE TABLE products (
    product_id    INT PRIMARY KEY AUTO_INCREMENT,
    product_name  VARCHAR(100)   NOT NULL,
    category_id   INT            NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL,
    stock_qty     INT            NOT NULL DEFAULT 0,
    supplier      VARCHAR(50),
    shelf_date    DATE           NOT NULL,
    status        ENUM('在售', '下架') DEFAULT '在售',
    FOREIGN KEY (category_id) REFERENCES categories(category_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- 4. 订单表
-- ----------------------------
CREATE TABLE orders (
    order_id      INT PRIMARY KEY AUTO_INCREMENT,
    customer_id   INT            NOT NULL,
    order_date    DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount  DECIMAL(12, 2) NOT NULL DEFAULT 0,
    payment_method ENUM('微信支付', '支付宝', '银行卡', '货到付款') NOT NULL,
    order_status  ENUM('已完成', '已取消', '退款中') DEFAULT '已完成',
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    INDEX idx_order_date (order_date),
    INDEX idx_customer (customer_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- 5. 订单明细表
-- ----------------------------
CREATE TABLE order_items (
    item_id       INT PRIMARY KEY AUTO_INCREMENT,
    order_id      INT            NOT NULL,
    product_id    INT            NOT NULL,
    quantity      INT            NOT NULL,
    unit_price    DECIMAL(10, 2) NOT NULL,
    subtotal      DECIMAL(12, 2) GENERATED ALWAYS AS (quantity * unit_price) STORED,
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    INDEX idx_order (order_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ----------------------------
-- 建表完成
-- ----------------------------
SELECT 'Tables created successfully' AS status;
