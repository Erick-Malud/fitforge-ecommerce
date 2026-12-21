-- ============================================================
-- FitForge E-commerce System
-- Database Testing and Validation
-- Database: fitforge_db
-- Author: Erick Malud
-- Version: 1.0.0
-- ============================================================

USE fitforge_db;

SET SESSION time_zone = '+00:00';


-- ============================================================
-- TEST MODULE 1: SCHEMA AND STRUCTURE
-- ============================================================


-- TEST 1.1: Verify Database Tables

SELECT
    COUNT(*) AS total_tables,
    15 AS expected_tables,
    CASE
        WHEN COUNT(*) = 15 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM information_schema.TABLES

WHERE TABLE_SCHEMA = 'fitforge_db'
    AND TABLE_TYPE = 'BASE TABLE';


-- TEST 1.2: Verify Storage Engine

SELECT
    ENGINE,
    COUNT(*) AS total_tables,
    CASE
        WHEN ENGINE = 'InnoDB' THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM information_schema.TABLES

WHERE TABLE_SCHEMA = 'fitforge_db'
    AND TABLE_TYPE = 'BASE TABLE'

GROUP BY ENGINE;


-- TEST 1.3: Verify Table Collation

SELECT
    TABLE_COLLATION,
    COUNT(*) AS total_tables,
    CASE
        WHEN TABLE_COLLATION = 'utf8mb4_unicode_ci'
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM information_schema.TABLES

WHERE TABLE_SCHEMA = 'fitforge_db'
    AND TABLE_TYPE = 'BASE TABLE'

GROUP BY TABLE_COLLATION;


-- TEST 1.4: Verify Database Constraints

SELECT
    CONSTRAINT_TYPE,
    COUNT(*) AS actual_count,

    CASE CONSTRAINT_TYPE
        WHEN 'PRIMARY KEY' THEN 15
        WHEN 'FOREIGN KEY' THEN 17
        WHEN 'UNIQUE' THEN 9
        WHEN 'CHECK' THEN 15
    END AS expected_count,

    CASE
        WHEN CONSTRAINT_TYPE = 'PRIMARY KEY'
            AND COUNT(*) = 15 THEN 'PASS'

        WHEN CONSTRAINT_TYPE = 'FOREIGN KEY'
            AND COUNT(*) = 17 THEN 'PASS'

        WHEN CONSTRAINT_TYPE = 'UNIQUE'
            AND COUNT(*) = 9 THEN 'PASS'

        WHEN CONSTRAINT_TYPE = 'CHECK'
            AND COUNT(*) = 15 THEN 'PASS'

        ELSE 'FAIL'
    END AS test_result

FROM information_schema.TABLE_CONSTRAINTS

WHERE CONSTRAINT_SCHEMA = 'fitforge_db'

GROUP BY CONSTRAINT_TYPE;


-- TEST 1.5: Verify Database Indexes

SELECT
    COUNT(DISTINCT TABLE_NAME, INDEX_NAME)
        AS actual_indexes,

    43 AS expected_indexes,

    CASE
        WHEN COUNT(DISTINCT TABLE_NAME, INDEX_NAME) = 43
            THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM information_schema.STATISTICS

WHERE TABLE_SCHEMA = 'fitforge_db';


-- ============================================================
-- TEST MODULE 2: DATA INTEGRITY
-- ============================================================

-- TEST 2.1: Verify Foreign Key Integrity

SELECT
    relationship_name,
    orphan_records,
    CASE
        WHEN orphan_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (

    SELECT
        'addresses -> users' AS relationship_name,
        COUNT(*) AS orphan_records
    FROM addresses a
    LEFT JOIN users u ON u.id = a.user_id
    WHERE u.id IS NULL

    UNION ALL

    SELECT 'products -> categories', COUNT(*)
    FROM products p
    LEFT JOIN categories c ON c.id = p.category_id
    WHERE c.id IS NULL

    UNION ALL

    SELECT 'product_images -> products', COUNT(*)
    FROM product_images pi
    LEFT JOIN products p ON p.id = pi.product_id
    WHERE p.id IS NULL

    UNION ALL

    SELECT 'exercises -> exercise_categories', COUNT(*)
    FROM exercises e
    LEFT JOIN exercise_categories ec
        ON ec.id = e.category_id
    WHERE ec.id IS NULL

    UNION ALL

    SELECT 'exercise_images -> exercises', COUNT(*)
    FROM exercise_images ei
    LEFT JOIN exercises e ON e.id = ei.exercise_id
    WHERE e.id IS NULL

    UNION ALL

    SELECT 'carts -> users', COUNT(*)
    FROM carts c
    LEFT JOIN users u ON u.id = c.user_id
    WHERE u.id IS NULL

    UNION ALL

    SELECT 'cart_items -> carts', COUNT(*)
    FROM cart_items ci
    LEFT JOIN carts c ON c.id = ci.cart_id
    WHERE c.id IS NULL

    UNION ALL

    SELECT 'cart_items -> products', COUNT(*)
    FROM cart_items ci
    LEFT JOIN products p ON p.id = ci.product_id
    WHERE p.id IS NULL

    UNION ALL

    SELECT 'orders -> users', COUNT(*)
    FROM orders o
    LEFT JOIN users u ON u.id = o.user_id
    WHERE u.id IS NULL

    UNION ALL

    SELECT 'order_items -> orders', COUNT(*)
    FROM order_items oi
    LEFT JOIN orders o ON o.id = oi.order_id
    WHERE o.id IS NULL

    UNION ALL

    SELECT 'order_items -> products', COUNT(*)
    FROM order_items oi
    LEFT JOIN products p ON p.id = oi.product_id
    WHERE p.id IS NULL

    UNION ALL

    SELECT 'payments -> orders', COUNT(*)
    FROM payments pay
    LEFT JOIN orders o ON o.id = pay.order_id
    WHERE o.id IS NULL

    UNION ALL

    SELECT 'order_status_history -> orders', COUNT(*)
    FROM order_status_history osh
    LEFT JOIN orders o ON o.id = osh.order_id
    WHERE o.id IS NULL

    UNION ALL

    SELECT 'order_status_history -> users', COUNT(*)
    FROM order_status_history osh
    LEFT JOIN users u ON u.id = osh.changed_by
    WHERE osh.changed_by IS NOT NULL
        AND u.id IS NULL

    UNION ALL

    SELECT 'inventory_transactions -> products', COUNT(*)
    FROM inventory_transactions it
    LEFT JOIN products p ON p.id = it.product_id
    WHERE p.id IS NULL

    UNION ALL

    SELECT 'inventory_transactions -> orders', COUNT(*)
    FROM inventory_transactions it
    LEFT JOIN orders o ON o.id = it.order_id
    WHERE it.order_id IS NOT NULL
        AND o.id IS NULL

    UNION ALL

    SELECT 'inventory_transactions -> users', COUNT(*)
    FROM inventory_transactions it
    LEFT JOIN users u ON u.id = it.performed_by
    WHERE it.performed_by IS NOT NULL
        AND u.id IS NULL

) AS integrity_checks;

-- TEST 2.2: Verify Unique Data Integrity

SELECT
    field_name,
    duplicate_records,
    CASE
        WHEN duplicate_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (

    SELECT
        'users.email' AS field_name,
        COUNT(*) - COUNT(DISTINCT email)
            AS duplicate_records
    FROM users

    UNION ALL

    SELECT
        'categories.slug',
        COUNT(*) - COUNT(DISTINCT slug)
    FROM categories

    UNION ALL

    SELECT
        'products.slug',
        COUNT(*) - COUNT(DISTINCT slug)
    FROM products

    UNION ALL

    SELECT
        'products.sku',
        COUNT(*) - COUNT(DISTINCT sku)
    FROM products

    UNION ALL

    SELECT
        'exercise_categories.slug',
        COUNT(*) - COUNT(DISTINCT slug)
    FROM exercise_categories

    UNION ALL

    SELECT
        'carts.user_id',
        COUNT(*) - COUNT(DISTINCT user_id)
    FROM carts

    UNION ALL

    SELECT
        'cart_items.cart_id + product_id',
        COUNT(*) - COUNT(DISTINCT cart_id, product_id)
    FROM cart_items

    UNION ALL

    SELECT
        'orders.order_number',
        COUNT(*) - COUNT(DISTINCT order_number)
    FROM orders

    UNION ALL

    SELECT
        'payments.transaction_id',
        COUNT(*) - COUNT(DISTINCT transaction_id)
    FROM payments
    WHERE transaction_id IS NOT NULL

) AS duplicate_checks;

-- TEST 2.3: Verify Sample Data Completeness

SELECT
    check_name,
    missing_records,
    CASE
        WHEN missing_records = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (

    SELECT
        'Products without images' AS check_name,
        COUNT(*) AS missing_records
    FROM products p
    WHERE NOT EXISTS (
        SELECT 1
        FROM product_images pi
        WHERE pi.product_id = p.id
    )

    UNION ALL

    SELECT
        'Exercises without images',
        COUNT(*)
    FROM exercises e
    WHERE NOT EXISTS (
        SELECT 1
        FROM exercise_images ei
        WHERE ei.exercise_id = e.id
    )

    UNION ALL

    SELECT
        'Orders without items',
        COUNT(*)
    FROM orders o
    WHERE NOT EXISTS (
        SELECT 1
        FROM order_items oi
        WHERE oi.order_id = o.id
    )

    UNION ALL

    SELECT
        'Orders without payment records',
        COUNT(*)
    FROM orders o
    WHERE NOT EXISTS (
        SELECT 1
        FROM payments pay
        WHERE pay.order_id = o.id
    )

    UNION ALL

    SELECT
        'Orders without status history',
        COUNT(*)
    FROM orders o
    WHERE NOT EXISTS (
        SELECT 1
        FROM order_status_history osh
        WHERE osh.order_id = o.id
    )

    UNION ALL

    SELECT
        'Products without inventory history',
        COUNT(*)
    FROM products p
    WHERE NOT EXISTS (
        SELECT 1
        FROM inventory_transactions it
        WHERE it.product_id = p.id
    )

) AS completeness_checks;


-- ============================================================
-- TEST MODULE 3: CONSTRAINT VALIDATION
-- ============================================================


-- ============================================================
-- TEST MODULE 4: BUSINESS LOGIC
-- ============================================================

-- TEST 4.1: Verify Order Item Calculations

SELECT
    'Order item calculations' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM order_items

WHERE line_total <> ROUND(quantity * unit_price, 2);

-- TEST 4.2: Verify Order Total Calculations

SELECT
    'Order total calculations' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM orders o

LEFT JOIN (
    SELECT
        order_id,
        SUM(line_total) AS calculated_subtotal
    FROM order_items
    GROUP BY order_id
) AS items

ON items.order_id = o.id

WHERE items.order_id IS NULL

    OR o.subtotal <> items.calculated_subtotal

    OR o.total_amount <> ROUND(
        o.subtotal
        + o.shipping_fee
        - o.discount_amount,
        2
    );

    -- TEST 4.3: Verify Payment Amounts

SELECT
    'Payment amount verification' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (
    SELECT o.id

    FROM orders o

    LEFT JOIN payments p
        ON p.order_id = o.id

    GROUP BY o.id

    HAVING COUNT(p.id) <> 1

        OR SUM(
            CASE
                WHEN p.amount <> o.total_amount
                    OR p.currency <> o.currency
                THEN 1
                ELSE 0
            END
        ) > 0

) AS invalid_payments;

-- TEST 4.4: Verify Payment Status

SELECT
    'Payment status verification' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM orders o

INNER JOIN payments p
    ON p.order_id = o.id

WHERE
    (
        o.status = 'pending'
        AND p.status <> 'pending'
    )

    OR (
        o.status IN (
            'confirmed',
            'processing',
            'shipped',
            'delivered'
        )
        AND p.status <> 'succeeded'
    )

    OR (
        o.status = 'cancelled'
        AND p.status <> 'cancelled'
    )

    OR (
        p.status = 'succeeded'
        AND p.paid_at IS NULL
    )

    OR (
        p.status IN ('pending', 'cancelled')
        AND p.paid_at IS NOT NULL
    );

    -- TEST 4.5: Verify Order Status History

SELECT
    'Order status history' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (
    SELECT
        h.*,

        LAG(CAST(h.new_status AS CHAR)) OVER (
            PARTITION BY h.order_id
            ORDER BY h.created_at, h.id
        ) AS previous_status,

        ROW_NUMBER() OVER (
            PARTITION BY h.order_id
            ORDER BY h.created_at, h.id
        ) AS first_sequence,

        ROW_NUMBER() OVER (
            PARTITION BY h.order_id
            ORDER BY h.created_at DESC, h.id DESC
        ) AS last_sequence

    FROM order_status_history h

) AS history

INNER JOIN orders o
    ON o.id = history.order_id

WHERE
    (
        history.first_sequence = 1
        AND (
            history.old_status IS NOT NULL
            OR history.new_status <> 'pending'
        )
    )

    OR (
        history.first_sequence > 1
        AND NOT (
            history.old_status <=> history.previous_status
        )
    )

    OR (
        history.first_sequence > 1
        AND history.old_status IS NOT NULL
        AND NOT (
            (
                history.old_status = 'pending'
                AND history.new_status IN (
                    'confirmed', 'cancelled'
                )
            )
            OR (
                history.old_status = 'confirmed'
                AND history.new_status = 'processing'
            )
            OR (
                history.old_status = 'processing'
                AND history.new_status = 'shipped'
            )
            OR (
                history.old_status = 'shipped'
                AND history.new_status = 'delivered'
            )
        )
    )

    OR (
        history.last_sequence = 1
        AND history.new_status <> o.status
    );

    -- TEST 4.6: Verify Inventory Stock Reconciliation

SELECT
    'Inventory stock reconciliation' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM products p

LEFT JOIN (
    SELECT
        product_id,

        SUM(
            CAST(stock_after AS SIGNED)
            - CAST(stock_before AS SIGNED)
        ) AS calculated_stock,

        SUM(
            CAST(reserved_after AS SIGNED)
            - CAST(reserved_before AS SIGNED)
        ) AS calculated_reserved

    FROM inventory_transactions

    GROUP BY product_id

) AS inventory

ON inventory.product_id = p.id

WHERE inventory.product_id IS NULL

    OR p.stock_quantity <> inventory.calculated_stock

    OR p.reserved_quantity <> inventory.calculated_reserved;

    -- TEST 4.7: Verify Reserved Stock

SELECT
    'Reserved stock verification' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM products p

LEFT JOIN (
    SELECT
        oi.product_id,
        SUM(oi.quantity) AS expected_reserved

    FROM order_items oi

    INNER JOIN orders o
        ON o.id = oi.order_id

    WHERE o.status = 'pending'

    GROUP BY oi.product_id

) AS reservations

ON reservations.product_id = p.id

WHERE p.reserved_quantity
    <> COALESCE(reservations.expected_reserved, 0);

    -- TEST 4.8: Verify Inventory Transaction History

SELECT
    'Inventory transaction history' AS test_name,
    COUNT(*) AS invalid_records,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (
    SELECT
        it.*,

        LAG(stock_after) OVER (
            PARTITION BY product_id
            ORDER BY created_at, id
        ) AS previous_stock,

        LAG(reserved_after) OVER (
            PARTITION BY product_id
            ORDER BY created_at, id
        ) AS previous_reserved,

        CAST(stock_after AS SIGNED)
            - CAST(stock_before AS SIGNED)
            AS stock_delta,

        CAST(reserved_after AS SIGNED)
            - CAST(reserved_before AS SIGNED)
            AS reserved_delta

    FROM inventory_transactions it

) AS history

WHERE stock_before <> COALESCE(previous_stock, 0)

    OR reserved_before <> COALESCE(previous_reserved, 0)

    OR (
        previous_stock IS NULL
        AND transaction_type <> 'restock'
    )

    OR quantity_change <> stock_delta

    OR reserved_before > stock_before

    OR reserved_after > stock_after

    OR (
        transaction_type = 'restock'
        AND (
            stock_delta <= 0
            OR reserved_delta <> 0
        )
    )

    OR (
        transaction_type = 'reserve'
        AND (
            stock_delta <> 0
            OR reserved_delta <= 0
        )
    )

    OR (
        transaction_type = 'release'
        AND (
            stock_delta <> 0
            OR reserved_delta >= 0
        )
    )

    OR (
        transaction_type = 'sale'
        AND (
            stock_delta >= 0
            OR reserved_delta <> stock_delta
        )
    );

    -- TEST 4.9: Verify Sales Revenue

SELECT
    'Sales revenue verification' AS test_name,

    COUNT(*) AS successful_payments,

    COALESCE(SUM(amount - refunded_amount), 0)
        AS actual_revenue,

    602.84 AS expected_revenue,

    CASE
        WHEN COUNT(*) = 7

        AND COALESCE(
            SUM(amount - refunded_amount), 0
        ) = 602.84

        THEN 'PASS'

        ELSE 'FAIL'

    END AS test_result

FROM payments

WHERE status = 'succeeded'
    AND currency = 'AUD';
-- ============================================================
-- TEST MODULE 5: TRANSACTION VALIDATION
-- ============================================================


-- ============================================================
-- TEST MODULE 6: SECURITY AND PERMISSIONS
-- ============================================================