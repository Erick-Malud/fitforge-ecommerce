
# FitForge — Database Data Dictionary

## Overview

Database: fitforge_db
Engine: MariaDB
Storage Engine: InnoDB
Character Set: utf8mb4
Currency: AUD
Time Storage: UTC

## Conventions

- PK: Primary Key
- FK: Foreign Key
- AI: Auto Increment
- UQ: Unique
- NN: Not Null
- All primary keys use INT UNSIGNED.
- Created and updated timestamps use UTC.
- Monetary values use DECIMAL(10,2).

## 1. users

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| first_name | VARCHAR(100) | NN |
| last_name | VARCHAR(100) | NN |
| email | VARCHAR(255) | NN, UQ |
| password_hash | VARCHAR(255) | NN |
| phone | VARCHAR(30) | NULL |
| role | ENUM | customer, admin |
| status | ENUM | active, inactive |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

## 2. addresses

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| user_id | INT UNSIGNED | FK, NN |
| recipient_name | VARCHAR(200) | NN |
| phone | VARCHAR(30) | NN |
| address_line_1 | VARCHAR(255) | NN |
| address_line_2 | VARCHAR(255) | NULL |
| suburb | VARCHAR(100) | NN |
| state | VARCHAR(50) | NN |
| postcode | VARCHAR(10) | NN |
| country | VARCHAR(100) | Default Australia |
| is_default | BOOLEAN | Default false |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

## 3. categories

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| name | VARCHAR(100) | NN |
| slug | VARCHAR(150) | NN, UQ |
| description | TEXT | NULL |
| image_url | VARCHAR(500) | NULL |
| status | ENUM | active, inactive |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

## 4. products

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| category_id | INT UNSIGNED | FK, NN |
| name | VARCHAR(255) | NN |
| slug | VARCHAR(255) | NN, UQ |
| sku | VARCHAR(100) | NN, UQ |
| description | TEXT | NULL |
| price | DECIMAL(10,2) | NN, non-negative |
| stock_quantity | INT UNSIGNED | Default 0 |
| reserved_quantity | INT UNSIGNED | Default 0 |
| status | ENUM | active, inactive |
| is_featured | BOOLEAN | Default false |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

Available stock equals stock_quantity minus reserved_quantity.

Reserved quantity must not exceed stock quantity.

## 5. product_images

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| product_id | INT UNSIGNED | FK, NN |
| image_url | VARCHAR(500) | NN |
| alt_text | VARCHAR(255) | NULL |
| is_primary | BOOLEAN | Default false |
| sort_order | INT UNSIGNED | Default 0 |
| created_at | DATETIME | Default current timestamp |

## 6. exercise_categories

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| name | VARCHAR(100) | NN |
| slug | VARCHAR(150) | NN, UQ |
| description | TEXT | NULL |
| image_url | VARCHAR(500) | NULL |
| status | ENUM | active, inactive |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

## 7. exercises

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| category_id | INT UNSIGNED | FK, NN |
| name | VARCHAR(255) | NN |
| description | TEXT | NULL |
| instructions | TEXT | NN |
| difficulty | ENUM | beginner, intermediate, advanced |
| equipment | VARCHAR(255) | NULL |
| video_url | VARCHAR(500) | NULL |
| recommended_sets | INT UNSIGNED | NULL |
| recommended_reps | VARCHAR(50) | NULL |
| status | ENUM | active, inactive |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

## 8. exercise_images

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| exercise_id | INT UNSIGNED | FK, NN |
| image_url | VARCHAR(500) | NN |
| alt_text | VARCHAR(255) | NULL |
| sort_order | INT UNSIGNED | Default 0 |
| created_at | DATETIME | Default current timestamp |

## 9. carts

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| user_id | INT UNSIGNED | FK, NN, UQ |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

Each customer has one reusable shopping cart.

## 10. cart_items

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| cart_id | INT UNSIGNED | FK, NN |
| product_id | INT UNSIGNED | FK, NN |
| quantity | INT UNSIGNED | Greater than 0 |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

Composite unique constraint: cart_id and product_id.

## 11. orders

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| user_id | INT UNSIGNED | FK, NN |
| order_number | VARCHAR(50) | NN, UQ |
| subtotal | DECIMAL(10,2) | NN |
| shipping_fee | DECIMAL(10,2) | Default 0 |
| discount_amount | DECIMAL(10,2) | Default 0 |
| total_amount | DECIMAL(10,2) | NN |
| currency | CHAR(3) | Default AUD |
| status | ENUM | Order status |
| recipient_name | VARCHAR(200) | NN |
| shipping_phone | VARCHAR(30) | NN |
| shipping_address_line_1 | VARCHAR(255) | NN |
| shipping_address_line_2 | VARCHAR(255) | NULL |
| shipping_suburb | VARCHAR(100) | NN |
| shipping_state | VARCHAR(50) | NN |
| shipping_postcode | VARCHAR(10) | NN |
| shipping_country | VARCHAR(100) | NN |
| notes | TEXT | NULL |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

Order statuses:

- pending
- confirmed
- processing
- shipped
- delivered
- cancelled

Order total equals subtotal plus shipping fee minus discount.

Shipping information is stored as a historical snapshot.

## 12. order_items

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| order_id | INT UNSIGNED | FK, NN |
| product_id | INT UNSIGNED | FK, NN |
| product_name | VARCHAR(255) | NN |
| product_sku | VARCHAR(100) | NN |
| quantity | INT UNSIGNED | Greater than 0 |
| unit_price | DECIMAL(10,2) | NN |
| line_total | DECIMAL(10,2) | NN |
| created_at | DATETIME | Default current timestamp |

Product name, SKU and price are historical snapshots.

Line total equals quantity multiplied by unit price.

## 13. order_status_history

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| order_id | INT UNSIGNED | FK, NN |
| changed_by | INT UNSIGNED | FK, NULL |
| old_status | ENUM | NULL |
| new_status | ENUM | NN |
| notes | TEXT | NULL |
| created_at | DATETIME | Default current timestamp |

A null changed_by value represents an automated system action.

## 14. payments

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| order_id | INT UNSIGNED | FK, NN |
| provider | VARCHAR(50) | Default stripe |
| transaction_id | VARCHAR(255) | UQ, NULL |
| amount | DECIMAL(10,2) | NN |
| currency | CHAR(3) | Default AUD |
| status | ENUM | Payment status |
| refunded_amount | DECIMAL(10,2) | Default 0 |
| failure_reason | VARCHAR(500) | NULL |
| paid_at | DATETIME | NULL |
| created_at | DATETIME | Default current timestamp |
| updated_at | DATETIME | Auto update |

Payment statuses:

- pending
- succeeded
- failed
- partially_refunded
- refunded
- cancelled

Payments are processed in Stripe Test Mode only.

Raw card data must never be stored.

## 15. inventory_transactions

| Column | Data Type | Constraint |
| --- | --- | --- |
| id | INT UNSIGNED | PK, AI |
| product_id | INT UNSIGNED | FK, NN |
| order_id | INT UNSIGNED | FK, NULL |
| performed_by | INT UNSIGNED | FK, NULL |
| transaction_type | ENUM | Inventory movement type |
| quantity_change | INT | NN |
| stock_before | INT UNSIGNED | NN |
| stock_after | INT UNSIGNED | NN |
| reserved_before | INT UNSIGNED | NN |
| reserved_after | INT UNSIGNED | NN |
| notes | TEXT | NULL |
| created_at | DATETIME | Default current timestamp |

Inventory movement types:

- restock
- reserve
- release
- sale
- return
- adjustment

Inventory updates must use database transactions.

## Design Notes

- Passwords are stored as secure hashes.
- Monetary values must be non-negative.
- Order prices and shipping addresses are historical snapshots.
- Order and inventory changes must be recorded.
- Stock reservation and payment processing must be consistent.
- UTC must be configured in the database connection.
- Foreign key rules, indexes, defaults and additional constraints
  will be finalized during SQL schema development.

## Project Status

Database tables and columns defined.

Next step: Entity Relationship Diagram (ERD).

## Author

Erick Malud
