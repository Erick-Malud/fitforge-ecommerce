# FitForge — Database Testing Report

## 1. Project Information

| Field | Details |
|---|---|
| Project | FitForge E-commerce System |
| Author | Erick Malud |
| Database | fitforge_db |
| Database Engine | MariaDB 10.4.24 |
| Database Server | XAMPP |
| Environment | Local Development |
| Report Date | 21 December 2026 |
| Version | 1.0.0 |
| Final Status | PASSED |

## 2. Testing Objectives

The objectives of database testing are to:

- Verify database structure and configuration.
- Validate relational data integrity.
- Confirm the enforcement of database constraints.
- Verify business logic and financial calculations.
- Validate inventory management calculations.
- Test database transaction behaviour.
- Verify database account permissions.
- Ensure sample data remains consistent after testing.

## 3. Database Overview

| Component | Total |
|---|---:|
| Database Tables | 15 |
| Primary Keys | 15 |
| Foreign Keys | 17 |
| Unique Constraints | 9 |
| CHECK Constraints | 15 |
| Database Indexes | 43 |
| Sample Data Records | 311 |

All tables use the InnoDB storage engine and
utf8mb4_unicode_ci collation.

## 4. Sample Data Distribution

| Table | Records |
|---|---:|
| users | 6 |
| addresses | 5 |
| categories | 6 |
| products | 30 |
| product_images | 30 |
| exercise_categories | 8 |
| exercises | 40 |
| exercise_images | 40 |
| carts | 5 |
| cart_items | 10 |
| orders | 10 |
| order_items | 20 |
| order_status_history | 25 |
| payments | 10 |
| inventory_transactions | 66 |
| Total | 311 |

## 5. Testing Summary

| Test Category | Total | Passed | Unresolved Failures |
|---|---:|---:|---:|
| Schema and Structure | 8 | 8 | 0 |
| Foreign Key Integrity | 17 | 17 | 0 |
| Unique Data Integrity | 9 | 9 | 0 |
| Sample Data Completeness | 6 | 6 | 0 |
| Constraint Testing | 7 | 7 | 0 |
| Business Logic Testing | 9 | 9 | 0 |
| Transaction Testing | 4 | 4 | 0 |
| Security Testing | 6 | 6 | 0 |
| Total | 66 | 66 | 0 |

Final success rate: 100%

## 6. Schema and Structure Testing

All schema and structure verification checks passed.

The following components were verified:

- Database table count
- InnoDB storage engine
- Table collation
- Primary key constraints
- Foreign key constraints
- Unique constraints
- CHECK constraints
- Database indexes

Result: 8/8 PASSED

## 7. Data Integrity Testing

All data integrity checks passed.

| Validation | Invalid Records |
|---|---:|
| Orphan records | 0 |
| Duplicate records | 0 |
| Missing related sample records | 0 |

Result: 32/32 PASSED

## 8. Constraint Testing

| Test | Constraint | Expected Error | Result |
|---|---|---:|---|
| 3.1 | Primary Key | 1062 | PASS |
| 3.2 | Unique SKU | 1062 | PASS |
| 3.3 | Foreign Key | 1452 | PASS |
| 3.4 | Product Price CHECK | 4025 | PASS |
| 3.5 | Reserved Stock CHECK | 4025 | PASS |
| 3.6 | NOT NULL | 1048 | PASS |
| 3.7 | DELETE RESTRICT | 1451 | PASS |

Result: 7/7 PASSED

### 8.1 Issue Identified and Resolved

During the initial constraint testing, the NOT NULL
test returned a warning instead of rejecting the
invalid update.

Root cause:

The default MariaDB SQL mode did not include
STRICT_TRANS_TABLES.

Resolution:

- Enabled STRICT_TRANS_TABLES for the testing session.
- Updated constraint-tests.sql to configure strict mode.
- Restored the original SQL mode after testing.
- Repeated all seven constraint tests successfully.

The global MariaDB configuration was not modified.

Future requirement:

The backend database connection must use strict SQL
mode and application-level input validation.

## 9. Business Logic Testing

| Test | Description | Result |
|---|---|---|
| 4.1 | Order item calculations | PASS |
| 4.2 | Order total calculations | PASS |
| 4.3 | Payment amount verification | PASS |
| 4.4 | Payment status verification | PASS |
| 4.5 | Order status history | PASS |
| 4.6 | Inventory stock reconciliation | PASS |
| 4.7 | Reserved stock verification | PASS |
| 4.8 | Inventory transaction history | PASS |
| 4.9 | Sales revenue verification | PASS |

Result: 9/9 PASSED

### 9.1 Payment Verification

| Payment Status | Records | Amount (AUD) |
|---|---:|---:|
| Succeeded | 7 | 602.84 |
| Pending | 2 | 207.96 |
| Cancelled | 1 | 36.98 |
| Total | 10 | 847.78 |

All payment records are simulated sample data.

### 9.2 Inventory Verification

| Inventory Metric | Quantity |
|---|---:|
| Initial Stock | 861 |
| Sold Units | 16 |
| Current Stock | 845 |
| Reserved Stock | 4 |
| Available Stock | 841 |

| Transaction Type | Records |
|---|---:|
| Restock | 30 |
| Reserve | 20 |
| Release | 2 |
| Sale | 14 |
| Total | 66 |

No invalid stock quantities or inconsistent inventory
history records were detected.

## 10. Transaction Testing

| Test | Description | Result |
|---|---|---|
| 5.1 | INSERT ROLLBACK | PASS |
| 5.2 | UPDATE ROLLBACK | PASS |
| 5.3 | SAVEPOINT ROLLBACK | PASS |
| 5.4 | COMMIT AND CLEANUP | PASS |

Result: 4/4 PASSED

Temporary test records were removed successfully.

The original product price of AUD 89.99 was restored
after the update rollback test.

The original sample data counts remained unchanged.

## 11. Database Security Testing

Database application account:

- Username: fitforge_user
- Host: 127.0.0.1
- Database: fitforge_db

### 11.1 Granted Permissions

| Permission | Status |
|---|---|
| SELECT | Allowed |
| INSERT | Allowed |
| UPDATE | Allowed |
| DELETE | Allowed |
| GRANT OPTION | Not granted |

### 11.2 Security Test Results

| Test | Description | Result |
|---|---|---|
| 6.1 | Account identity | PASS |
| 6.2 | Database-level permissions | PASS |
| 6.3 | Global privileges | PASS |
| 6.4 | Additional permissions | PASS |
| 6.5 | Allowed product data access | PASS |
| 6.6 | Restricted system database access | PASS |

Unauthorized global privileges: 0

Additional direct permissions: 0

Access to mysql.user was denied with error 1142,
as expected.

Result: 6/6 PASSED

### 11.3 Environment File Protection

The backend .env file is excluded by .gitignore
and was verified as not tracked by Git.

Database credentials are not included in this report.

## 12. SQL Testing Files

| File | Purpose |
|---|---|
| database/schema.sql | Database structure |
| database/seed.sql | Sample data generation |
| database/validation.sql | Read-only validation |
| database/constraint-tests.sql | Negative constraint tests |
| database/transaction-tests.sql | Transaction tests |
| database/security-tests.sql | Permission verification |

## 13. Running the Tests

Connect to the local FitForge database using the
restricted application database account.

Run the following files in the MariaDB client:

    SOURCE C:/Projects/fitforge-ecommerce/database/validation.sql;

    SOURCE C:/Projects/fitforge-ecommerce/database/constraint-tests.sql;

    SOURCE C:/Projects/fitforge-ecommerce/database/transaction-tests.sql;

    SOURCE C:/Projects/fitforge-ecommerce/database/security-tests.sql;

Constraint tests intentionally generate expected SQL
errors.

The final security test intentionally generates an
access denied error.

The seed.sql file is intended for a fresh, empty
FitForge database and should not be imported repeatedly
into an already populated database.

## 14. Testing Scope and Limitations

The tests were performed against the local development
database using predefined sample data.

The results do not represent production security
certification or complete application testing.

The following areas require further testing during
backend and application development:

- API authentication
- JWT token validation
- Password hashing and login verification
- Admin and customer authorization
- SQL injection prevention
- Concurrent inventory updates
- Payment provider integration
- API performance and load testing
- Mobile application integration

## 15. Conclusion

The FitForge database successfully passed all 66
planned database verification checks after resolving
the SQL strict mode configuration issue.

The database structure, relational integrity, business
calculations, inventory history, transaction behaviour,
and tested database permissions meet the current
portfolio development requirements.

The database is ready for the next phase of backend
API development.

---

Developed by Erick Malud

FitForge — Train. Shop. Transform.