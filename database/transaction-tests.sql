-- ============================================================
-- FitForge E-commerce System
-- Database Transaction Testing
-- Database: fitforge_db
-- Author: Erick Malud
-- Version: 1.0.0
-- ============================================================

USE fitforge_db;

SET SESSION time_zone = '+00:00';


-- Generate a unique temporary test identifier

SET @test_slug = CONCAT('transaction-test-', UUID());

SELECT @test_slug AS temporary_test_slug;


-- ============================================================
-- TEST 5.1: INSERT ROLLBACK
-- ============================================================

START TRANSACTION;

INSERT INTO categories (
    name,
    slug,
    description
)
VALUES (
    'Transaction Test Category',
    @test_slug,
    'Temporary insert rollback test'
);

SELECT COUNT(*) INTO @inserted_count
FROM categories
WHERE slug = @test_slug;

ROLLBACK;

SELECT
    'INSERT ROLLBACK' AS test_name,

    @inserted_count AS inserted_records,

    COUNT(*) AS remaining_records,

    CASE
        WHEN @inserted_count = 1
            AND COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM categories

WHERE slug = @test_slug;


-- ============================================================
-- TEST 5.2: UPDATE ROLLBACK
-- ============================================================

SELECT price INTO @original_price
FROM products
WHERE sku = 'FF-EQ-001';

START TRANSACTION;

UPDATE products
SET price = price + 10.00
WHERE sku = 'FF-EQ-001';

SELECT price INTO @modified_price
FROM products
WHERE sku = 'FF-EQ-001';

ROLLBACK;

SELECT
    'UPDATE ROLLBACK' AS test_name,

    @original_price AS original_price,

    @modified_price AS modified_price,

    price AS restored_price,

    CASE
        WHEN @modified_price = @original_price + 10.00
            AND price = @original_price THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM products

WHERE sku = 'FF-EQ-001';


-- ============================================================
-- TEST 5.3: SAVEPOINT
-- ============================================================

START TRANSACTION;

INSERT INTO categories (
    name,
    slug,
    description
)
VALUES (
    'Original Test Name',
    @test_slug,
    'Temporary savepoint test'
);

SAVEPOINT before_name_update;

UPDATE categories
SET name = 'Modified Test Name'
WHERE slug = @test_slug;

SELECT name INTO @modified_name
FROM categories
WHERE slug = @test_slug;

ROLLBACK TO SAVEPOINT before_name_update;

SELECT name INTO @restored_name
FROM categories
WHERE slug = @test_slug;

ROLLBACK;

SELECT
    'SAVEPOINT ROLLBACK' AS test_name,

    @modified_name AS modified_name,

    @restored_name AS restored_name,

    COUNT(*) AS remaining_records,

    CASE
        WHEN @modified_name = 'Modified Test Name'
            AND @restored_name = 'Original Test Name'
            AND COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM categories

WHERE slug = @test_slug;


-- ============================================================
-- TEST 5.4: COMMIT
-- ============================================================

START TRANSACTION;

INSERT INTO categories (
    name,
    slug,
    description
)
VALUES (
    'Commit Test Category',
    @test_slug,
    'Temporary commit test'
);

COMMIT;

SELECT COUNT(*) INTO @committed_count
FROM categories
WHERE slug = @test_slug;


-- Remove the temporary test record

START TRANSACTION;

DELETE FROM categories
WHERE slug = @test_slug;

COMMIT;


-- Verify commit and cleanup

SELECT
    'COMMIT AND CLEANUP' AS test_name,

    @committed_count AS committed_records,

    COUNT(*) AS remaining_records,

    CASE
        WHEN @committed_count = 1
            AND COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM categories

WHERE slug = @test_slug;


-- ============================================================
-- FINAL DATA VERIFICATION
-- ============================================================

SELECT
    (SELECT COUNT(*) FROM categories)
        AS total_categories,

    (SELECT COUNT(*) FROM products)
        AS total_products,

    (SELECT COUNT(*) FROM orders)
        AS total_orders,

    (SELECT COUNT(*) FROM inventory_transactions)
        AS total_inventory_transactions;