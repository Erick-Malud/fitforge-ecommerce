-- ============================================================
-- FitForge E-commerce System
-- Database Security Testing
-- Database: fitforge_db
-- Author: Erick Malud
-- Version: 1.0.0
--
-- Run using the fitforge_user account.
-- TEST 6.6 intentionally generates an access denied error.
-- ============================================================

USE fitforge_db;


-- Identify authenticated database account

SET @test_grantee = CONCAT(
    QUOTE(SUBSTRING_INDEX(CURRENT_USER(), '@', 1)),
    '@',
    QUOTE(SUBSTRING_INDEX(CURRENT_USER(), '@', -1))
);


-- ============================================================
-- TEST 6.1: DATABASE ACCOUNT IDENTITY
-- ============================================================

SELECT
    'Database account identity' AS test_name,

    CURRENT_USER() AS authenticated_user,

    DATABASE() AS active_database,

    CURRENT_ROLE() AS active_role,

    CASE
        WHEN CURRENT_USER() = 'fitforge_user@127.0.0.1'
            AND DATABASE() = 'fitforge_db'
            AND CURRENT_ROLE() IS NULL
        THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result;


-- ============================================================
-- TEST 6.2: DATABASE-LEVEL PERMISSIONS
-- ============================================================

SELECT
    PRIVILEGE_TYPE,
    IS_GRANTABLE

FROM information_schema.SCHEMA_PRIVILEGES

WHERE GRANTEE = @test_grantee
    AND TABLE_SCHEMA = 'fitforge_db'

ORDER BY PRIVILEGE_TYPE;


SELECT
    'Database-level permissions' AS test_name,

    COUNT(*) AS total_permissions,

    CASE
        WHEN COUNT(*) = 4

        AND COUNT(
            DISTINCT CASE
                WHEN PRIVILEGE_TYPE IN (
                    'SELECT',
                    'INSERT',
                    'UPDATE',
                    'DELETE'
                )

                AND IS_GRANTABLE = 'NO'

                THEN PRIVILEGE_TYPE
            END
        ) = 4

        THEN 'PASS'

        ELSE 'FAIL'

    END AS test_result

FROM information_schema.SCHEMA_PRIVILEGES

WHERE GRANTEE = @test_grantee
    AND TABLE_SCHEMA = 'fitforge_db';


-- ============================================================
-- TEST 6.3: GLOBAL PRIVILEGES
-- ============================================================

SELECT
    'Global privileges' AS test_name,

    COUNT(*) AS unauthorized_global_privileges,

    CASE
        WHEN COUNT(*) = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM information_schema.USER_PRIVILEGES

WHERE GRANTEE = @test_grantee
    AND PRIVILEGE_TYPE <> 'USAGE';


-- ============================================================
-- TEST 6.4: ADDITIONAL DATABASE PERMISSIONS
-- ============================================================

SELECT
    'Additional database permissions' AS test_name,

    additional_permissions,

    CASE
        WHEN additional_permissions = 0 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM (
    SELECT
        (
            SELECT COUNT(*)
            FROM information_schema.SCHEMA_PRIVILEGES
            WHERE GRANTEE = @test_grantee
                AND TABLE_SCHEMA <> 'fitforge_db'
        )

        + (
            SELECT COUNT(*)
            FROM information_schema.TABLE_PRIVILEGES
            WHERE GRANTEE = @test_grantee
        )

        + (
            SELECT COUNT(*)
            FROM information_schema.COLUMN_PRIVILEGES
            WHERE GRANTEE = @test_grantee
        )

        AS additional_permissions

) AS permission_checks;


-- ============================================================
-- TEST 6.5: ALLOWED DATA ACCESS
-- ============================================================

SELECT
    'Allowed product data access' AS test_name,

    COUNT(*) AS total_products,

    CASE
        WHEN COUNT(*) = 30 THEN 'PASS'
        ELSE 'FAIL'
    END AS test_result

FROM products;


-- ============================================================
-- TEST 6.6: RESTRICTED SYSTEM DATABASE ACCESS
-- ============================================================

SELECT
    'Restricted system database access' AS test_name;


-- Expected result: Access denied

SELECT COUNT(*) AS system_users
FROM mysql.user;