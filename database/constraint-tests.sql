-- ============================================================
-- FitForge E-commerce System
-- Database Constraint Testing
-- Database: fitforge_db
-- Author: Erick Malud
-- Version: 1.0.0
--
-- WARNING:
-- These tests intentionally generate SQL errors.
-- Every test is protected by a transaction and rollback.
-- ============================================================

USE fitforge_db;

-- Save Original SQL Mode

SET @original_sql_mode = @@SESSION.sql_mode;


-- Enable Strict SQL Mode for Testing

SET SESSION sql_mode = CASE

    WHEN FIND_IN_SET(
        'STRICT_TRANS_TABLES',
        @@SESSION.sql_mode
    ) > 0

    THEN @@SESSION.sql_mode

    ELSE CONCAT_WS(
        ',',
        NULLIF(@@SESSION.sql_mode, ''),
        'STRICT_TRANS_TABLES'
    )

END;


-- Verify Testing SQL Mode

SELECT @@SESSION.sql_mode AS testing_sql_mode;


-- TEST 3.1: Primary Key Constraint

SELECT 'TEST 3.1: Primary Key Constraint' AS test_name;

START TRANSACTION;

INSERT INTO categories (
    id,
    name,
    slug,
    description
)
SELECT
    id,
    'Constraint Test Category',
    'constraint-test-pk',
    'Temporary testing record'
FROM categories
WHERE slug = 'equipment';

ROLLBACK;


-- TEST 3.2: Unique Constraint

SELECT 'TEST 3.2: Unique SKU Constraint' AS test_name;

START TRANSACTION;

UPDATE products
SET sku = 'FF-EQ-001'
WHERE sku = 'FF-EQ-002';

ROLLBACK;


-- TEST 3.3: Foreign Key Constraint

SELECT 'TEST 3.3: Foreign Key Constraint' AS test_name;

START TRANSACTION;

UPDATE products
SET category_id = (
    SELECT MAX(id) + 1
    FROM categories
)
WHERE sku = 'FF-EQ-001';

ROLLBACK;


-- TEST 3.4: Product Price CHECK Constraint

SELECT 'TEST 3.4: Product Price Constraint' AS test_name;

START TRANSACTION;

UPDATE products
SET price = -100.00
WHERE sku = 'FF-EQ-001';

ROLLBACK;


-- TEST 3.5: Reserved Stock CHECK Constraint

SELECT 'TEST 3.5: Reserved Stock Constraint' AS test_name;

START TRANSACTION;

UPDATE products
SET reserved_quantity = stock_quantity + 1
WHERE sku = 'FF-EQ-001';

ROLLBACK;


-- TEST 3.6: NOT NULL Constraint

SELECT 'TEST 3.6: NOT NULL Constraint' AS test_name;

START TRANSACTION;

UPDATE products
SET name = NULL
WHERE sku = 'FF-EQ-001';

ROLLBACK;


-- TEST 3.7: DELETE RESTRICT Constraint

SELECT 'TEST 3.7: DELETE RESTRICT Constraint' AS test_name;

START TRANSACTION;

DELETE FROM categories
WHERE slug = 'equipment';

ROLLBACK;

-- Restore Original SQL Mode

SET SESSION sql_mode = @original_sql_mode;