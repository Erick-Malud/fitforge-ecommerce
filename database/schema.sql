
-- ============================================================
-- FitForge E-commerce System
-- Database Schema
-- Database Engine: MariaDB 10.4
-- Storage Engine: InnoDB
-- Character Set: utf8mb4
-- Currency: AUD
-- Time Storage: UTC
-- Author: Erick Malud
-- Version: 1.0.0
-- ============================================================

CREATE DATABASE IF NOT EXISTS fitforge_db
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE fitforge_db;

SET SESSION time_zone = '+00:00';


-- ============================================================
-- MODULE 1: USER MANAGEMENT
-- ============================================================

-- 01. Users

CREATE TABLE IF NOT EXISTS users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(30) NULL,
    role ENUM('customer', 'admin')
        NOT NULL DEFAULT 'customer',
    status ENUM('active', 'inactive')
        NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_users_email UNIQUE (email),

    INDEX idx_users_role_status (role, status)

) ENGINE=InnoDB;


-- 02. Addresses

CREATE TABLE IF NOT EXISTS addresses (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    recipient_name VARCHAR(200) NOT NULL,
    phone VARCHAR(30) NOT NULL,
    address_line_1 VARCHAR(255) NOT NULL,
    address_line_2 VARCHAR(255) NULL,
    suburb VARCHAR(100) NOT NULL,
    state VARCHAR(50) NOT NULL,
    postcode VARCHAR(10) NOT NULL,
    country VARCHAR(100) NOT NULL DEFAULT 'Australia',
    is_default BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_addresses_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT

) ENGINE=InnoDB;


-- ============================================================
-- MODULE 2: PRODUCT MANAGEMENT
-- ============================================================

-- 03. Product Categories

CREATE TABLE IF NOT EXISTS categories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(150) NOT NULL,
    description TEXT NULL,
    image_url VARCHAR(500) NULL,
    status ENUM('active', 'inactive')
        NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_categories_slug UNIQUE (slug)

) ENGINE=InnoDB;


-- 04. Products

CREATE TABLE IF NOT EXISTS products (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED NOT NULL,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(255) NOT NULL,
    sku VARCHAR(100) NOT NULL,
    description TEXT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock_quantity INT UNSIGNED NOT NULL DEFAULT 0,
    reserved_quantity INT UNSIGNED NOT NULL DEFAULT 0,
    status ENUM('active', 'inactive')
        NOT NULL DEFAULT 'active',
    is_featured BOOLEAN NOT NULL DEFAULT FALSE,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_products_slug UNIQUE (slug),
    CONSTRAINT uq_products_sku UNIQUE (sku),

    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id)
        REFERENCES categories(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT chk_products_price
        CHECK (price >= 0),

    CONSTRAINT chk_products_reserved_stock
        CHECK (reserved_quantity <= stock_quantity),

    INDEX idx_products_category_status
        (category_id, status),

    INDEX idx_products_status_featured
        (status, is_featured),

    INDEX idx_products_name (name)

) ENGINE=InnoDB;


-- 05. Product Images

CREATE TABLE IF NOT EXISTS product_images (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255) NULL,
    is_primary BOOLEAN NOT NULL DEFAULT FALSE,
    sort_order INT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_product_images_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT

) ENGINE=InnoDB;


-- ============================================================
-- MODULE 3: EXERCISE MANAGEMENT
-- ============================================================

-- 06. Exercise Categories

CREATE TABLE IF NOT EXISTS exercise_categories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(150) NOT NULL,
    description TEXT NULL,
    image_url VARCHAR(500) NULL,
    status ENUM('active', 'inactive')
        NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_exercise_categories_slug
        UNIQUE (slug)

) ENGINE=InnoDB;


-- 07. Exercises

CREATE TABLE IF NOT EXISTS exercises (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    category_id INT UNSIGNED NOT NULL,
    name VARCHAR(255) NOT NULL,
    description TEXT NULL,
    instructions TEXT NOT NULL,
    difficulty ENUM(
        'beginner',
        'intermediate',
        'advanced'
    ) NOT NULL DEFAULT 'beginner',
    equipment VARCHAR(255) NULL,
    video_url VARCHAR(500) NULL,
    recommended_sets INT UNSIGNED NULL,
    recommended_reps VARCHAR(50) NULL,
    status ENUM('active', 'inactive')
        NOT NULL DEFAULT 'active',
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_exercises_category
        FOREIGN KEY (category_id)
        REFERENCES exercise_categories(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT chk_exercises_recommended_sets
        CHECK (
            recommended_sets IS NULL
            OR recommended_sets > 0
        ),

    INDEX idx_exercises_category_status
        (category_id, status)

) ENGINE=InnoDB;


-- 08. Exercise Images

CREATE TABLE IF NOT EXISTS exercise_images (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    exercise_id INT UNSIGNED NOT NULL,
    image_url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255) NULL,
    sort_order INT UNSIGNED NOT NULL DEFAULT 0,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_exercise_images_exercise
        FOREIGN KEY (exercise_id)
        REFERENCES exercises(id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT

) ENGINE=InnoDB;


-- ============================================================
-- MODULE 4: SHOPPING CART
-- ============================================================

-- 09. Carts

CREATE TABLE IF NOT EXISTS carts (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_carts_user UNIQUE (user_id),

    CONSTRAINT fk_carts_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT

) ENGINE=InnoDB;


-- 10. Cart Items

CREATE TABLE IF NOT EXISTS cart_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    cart_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_cart_items_cart_product
        UNIQUE (cart_id, product_id),

    CONSTRAINT fk_cart_items_cart
        FOREIGN KEY (cart_id)
        REFERENCES carts(id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT,

    CONSTRAINT fk_cart_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE CASCADE
        ON UPDATE RESTRICT,

    CONSTRAINT chk_cart_items_quantity
        CHECK (quantity > 0)

) ENGINE=InnoDB;


-- ============================================================
-- MODULE 5: ORDER MANAGEMENT
-- ============================================================

-- 11. Orders

CREATE TABLE IF NOT EXISTS orders (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    order_number VARCHAR(50) NOT NULL,
    subtotal DECIMAL(10,2) NOT NULL,
    shipping_fee DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    discount_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    total_amount DECIMAL(10,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'AUD',
    status ENUM(
        'pending',
        'confirmed',
        'processing',
        'shipped',
        'delivered',
        'cancelled'
    ) NOT NULL DEFAULT 'pending',

    -- Historical shipping address snapshot
    recipient_name VARCHAR(200) NOT NULL,
    shipping_phone VARCHAR(30) NOT NULL,
    shipping_address_line_1 VARCHAR(255) NOT NULL,
    shipping_address_line_2 VARCHAR(255) NULL,
    shipping_suburb VARCHAR(100) NOT NULL,
    shipping_state VARCHAR(50) NOT NULL,
    shipping_postcode VARCHAR(10) NOT NULL,
    shipping_country VARCHAR(100) NOT NULL,
    notes TEXT NULL,

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_orders_order_number
        UNIQUE (order_number),

    CONSTRAINT fk_orders_user
        FOREIGN KEY (user_id)
        REFERENCES users(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT chk_orders_amounts
        CHECK (
            subtotal >= 0
            AND shipping_fee >= 0
            AND discount_amount >= 0
            AND total_amount >= 0
        ),

    CONSTRAINT chk_orders_total
        CHECK (
            total_amount =
            subtotal + shipping_fee - discount_amount
        ),

    CONSTRAINT chk_orders_currency
        CHECK (currency = 'AUD'),

    INDEX idx_orders_user_created
        (user_id, created_at),

    INDEX idx_orders_status_created
        (status, created_at)

) ENGINE=InnoDB;


-- 12. Order Items

CREATE TABLE IF NOT EXISTS order_items (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    product_id INT UNSIGNED NOT NULL,

    -- Historical product snapshots
    product_name VARCHAR(255) NOT NULL,
    product_sku VARCHAR(100) NOT NULL,
    quantity INT UNSIGNED NOT NULL,
    unit_price DECIMAL(10,2) NOT NULL,
    line_total DECIMAL(10,2) NOT NULL,

    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_order_items_order
        FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_order_items_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT chk_order_items_quantity
        CHECK (quantity > 0),

    CONSTRAINT chk_order_items_price
        CHECK (unit_price >= 0 AND line_total >= 0),

    CONSTRAINT chk_order_items_total
        CHECK (line_total = quantity * unit_price)

) ENGINE=InnoDB;


-- 13. Order Status History

CREATE TABLE IF NOT EXISTS order_status_history (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    changed_by INT UNSIGNED NULL,

    old_status ENUM(
        'pending',
        'confirmed',
        'processing',
        'shipped',
        'delivered',
        'cancelled'
    ) NULL,

    new_status ENUM(
        'pending',
        'confirmed',
        'processing',
        'shipped',
        'delivered',
        'cancelled'
    ) NOT NULL,

    notes TEXT NULL,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_order_history_order
        FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_order_history_user
        FOREIGN KEY (changed_by)
        REFERENCES users(id)
        ON DELETE SET NULL
        ON UPDATE RESTRICT,

    INDEX idx_order_history_order_created
        (order_id, created_at)

) ENGINE=InnoDB;


-- ============================================================
-- MODULE 6: PAYMENT MANAGEMENT
-- ============================================================

-- 14. Payments

CREATE TABLE IF NOT EXISTS payments (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    order_id INT UNSIGNED NOT NULL,
    provider VARCHAR(50) NOT NULL DEFAULT 'stripe',
    transaction_id VARCHAR(255) NULL,
    amount DECIMAL(10,2) NOT NULL,
    currency CHAR(3) NOT NULL DEFAULT 'AUD',

    status ENUM(
        'pending',
        'succeeded',
        'failed',
        'partially_refunded',
        'refunded',
        'cancelled'
    ) NOT NULL DEFAULT 'pending',

    refunded_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    failure_reason VARCHAR(500) NULL,
    paid_at DATETIME NULL,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uq_payments_transaction_id
        UNIQUE (transaction_id),

    CONSTRAINT fk_payments_order
        FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT chk_payments_amount
        CHECK (amount >= 0),

    CONSTRAINT chk_payments_refunded_amount
        CHECK (
            refunded_amount >= 0
            AND refunded_amount <= amount
        ),

    CONSTRAINT chk_payments_currency
        CHECK (currency = 'AUD'),

    INDEX idx_payments_order_status
        (order_id, status)

) ENGINE=InnoDB;


-- ============================================================
-- MODULE 7: INVENTORY MANAGEMENT
-- ============================================================

-- 15. Inventory Transactions

CREATE TABLE IF NOT EXISTS inventory_transactions (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    product_id INT UNSIGNED NOT NULL,
    order_id INT UNSIGNED NULL,
    performed_by INT UNSIGNED NULL,

    transaction_type ENUM(
        'restock',
        'reserve',
        'release',
        'sale',
        'return',
        'adjustment'
    ) NOT NULL,

    quantity_change INT NOT NULL,
    stock_before INT UNSIGNED NOT NULL,
    stock_after INT UNSIGNED NOT NULL,
    reserved_before INT UNSIGNED NOT NULL,
    reserved_after INT UNSIGNED NOT NULL,
    notes TEXT NULL,
    created_at DATETIME NOT NULL
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_inventory_product
        FOREIGN KEY (product_id)
        REFERENCES products(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_inventory_order
        FOREIGN KEY (order_id)
        REFERENCES orders(id)
        ON DELETE RESTRICT
        ON UPDATE RESTRICT,

    CONSTRAINT fk_inventory_user
        FOREIGN KEY (performed_by)
        REFERENCES users(id)
        ON DELETE SET NULL
        ON UPDATE RESTRICT,

    CONSTRAINT chk_inventory_reserved_before
        CHECK (reserved_before <= stock_before),

    CONSTRAINT chk_inventory_reserved_after
        CHECK (reserved_after <= stock_after),

    INDEX idx_inventory_product_created
        (product_id, created_at)

) ENGINE=InnoDB;


-- ============================================================
-- SCHEMA VERIFICATION
-- ============================================================

SHOW TABLES;

SELECT
    COUNT(*) AS total_tables
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'fitforge_db'
    AND TABLE_TYPE = 'BASE TABLE';

SELECT
    COUNT(*) AS total_foreign_keys
FROM information_schema.TABLE_CONSTRAINTS
WHERE CONSTRAINT_SCHEMA = 'fitforge_db'
    AND CONSTRAINT_TYPE = 'FOREIGN KEY';

-- Expected result:
-- Total tables: 15
-- Total foreign keys: 17

-- ============================================================
-- END OF SCHEMA
-- ============================================================
