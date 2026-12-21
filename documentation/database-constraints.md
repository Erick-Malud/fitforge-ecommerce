
# FitForge — Database Keys, Constraints and Indexes

## 1. Overview

This document defines the primary keys, foreign keys,
referential integrity rules, unique constraints,
check constraints and indexes for the FitForge database.

## 2. Primary Keys

All 15 database tables use the following primary key:

    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY

Primary keys uniquely identify individual database records.
Primary key values must not be modified.

## 3. Foreign Key Rules

| Child Table | Foreign Key | Parent Table | ON DELETE |
| --- | --- | --- | --- |
| addresses | user_id | users | CASCADE |
| carts | user_id | users | CASCADE |
| orders | user_id | users | RESTRICT |
| products | category_id | categories | RESTRICT |
| product_images | product_id | products | CASCADE |
| cart_items | cart_id | carts | CASCADE |
| cart_items | product_id | products | CASCADE |
| order_items | order_id | orders | RESTRICT |
| order_items | product_id | products | RESTRICT |
| payments | order_id | orders | RESTRICT |
| order_status_history | order_id | orders | RESTRICT |
| order_status_history | changed_by | users | SET NULL |
| inventory_transactions | product_id | products | RESTRICT |
| inventory_transactions | order_id | orders | RESTRICT |
| inventory_transactions | performed_by | users | SET NULL |
| exercises | category_id | exercise_categories | RESTRICT |
| exercise_images | exercise_id | exercises | CASCADE |

All foreign keys reference the id column of their parent table.

All foreign keys use ON UPDATE RESTRICT.

Nullable foreign keys:

- order_status_history.changed_by
- inventory_transactions.order_id
- inventory_transactions.performed_by

## 4. Referential Integrity

### CASCADE

Dependent records may be automatically removed when
their parent record is deleted.

### RESTRICT

Parent records cannot be deleted while dependent
records exist.

### SET NULL

Dependent records are retained, but their foreign
key value becomes NULL when the parent is deleted.

## 5. Unique Constraints

| Table | Unique Columns |
| --- | --- |
| users | email |
| categories | slug |
| products | slug |
| products | sku |
| exercise_categories | slug |
| carts | user_id |
| cart_items | cart_id, product_id |
| orders | order_number |
| payments | transaction_id |

The cart_items table uses a composite unique constraint
to prevent duplicate product records within the same cart.

The payment transaction identifier may be NULL until
a provider transaction is created.

## 6. Check Constraints

### Products

- price >= 0
- stock_quantity >= 0
- reserved_quantity >= 0
- reserved_quantity <= stock_quantity

### Cart Items

- quantity > 0

### Orders

- subtotal >= 0
- shipping_fee >= 0
- discount_amount >= 0
- total_amount >= 0
- total_amount = subtotal + shipping_fee - discount_amount
- currency = AUD

### Order Items

- quantity > 0
- unit_price >= 0
- line_total >= 0
- line_total = quantity * unit_price

### Payments

- amount >= 0
- refunded_amount >= 0
- refunded_amount <= amount
- currency = AUD

### Inventory Transactions

- stock_before >= 0
- stock_after >= 0
- reserved_before >= 0
- reserved_after >= 0
- reserved_before <= stock_before
- reserved_after <= stock_after

## 7. Default Values

| Field | Default |
| --- | --- |
| users.role | customer |
| users.status | active |
| addresses.country | Australia |
| addresses.is_default | false |
| categories.status | active |
| products.status | active |
| products.stock_quantity | 0 |
| products.reserved_quantity | 0 |
| products.is_featured | false |
| product_images.is_primary | false |
| product_images.sort_order | 0 |
| exercise_categories.status | active |
| exercises.status | active |
| exercises.difficulty | beginner |
| exercise_images.sort_order | 0 |
| orders.status | pending |
| orders.shipping_fee | 0.00 |
| orders.discount_amount | 0.00 |
| orders.currency | AUD |
| payments.provider | stripe |
| payments.status | pending |
| payments.currency | AUD |
| payments.refunded_amount | 0.00 |

Created timestamps use CURRENT_TIMESTAMP.

Updated timestamps use CURRENT_TIMESTAMP
with ON UPDATE CURRENT_TIMESTAMP.

Database connections must use UTC.

## 8. Planned Indexes

| Table | Index Columns | Purpose |
| --- | --- | --- |
| users | role, status | User filtering |
| products | category_id, status | Product filtering |
| products | status, is_featured | Featured products |
| products | name | Product lookup |
| exercises | category_id, status | Exercise filtering |
| orders | user_id, created_at | Customer order history |
| orders | status, created_at | Order management |
| payments | order_id, status | Payment lookup |
| inventory_transactions | product_id, created_at | Stock history |
| order_status_history | order_id, created_at | Order status history |

Primary keys and unique constraints already provide indexes.
Foreign key indexes must also be available.

Redundant indexes should be avoided.

## 9. Data Protection Rules

- Passwords must be securely hashed.
- Database credentials must not be committed to GitHub.
- Historical orders and payments must not be hard deleted.
- Products referenced by historical orders must be retained.
- Product and user deactivation should use status fields.
- Raw payment card information must never be stored.
- All monetary values use AUD.
- Payment processing is restricted to Stripe Test Mode.

## 10. Application-Level Business Rules

The backend must enforce rules that cannot be completely
enforced using individual database constraints.

- Only administrators can manage products and inventory.
- Customers can only access their own private records.
- Only customer accounts may own shopping carts.
- Each customer may have at most one default address.
- Each product may have at most one primary image.
- Product prices must be calculated on the backend.
- Order subtotals must match their order items.
- Payment totals must match the corresponding order amount.
- Payment confirmations must be idempotent.
- Stock reservations must use atomic database transactions.
- Expired or cancelled reservations must be released.
- Duplicate inventory movements must be prevented.
- Order status transitions must be validated.
- Historical order and inventory records must be retained.

## 11. Related Documentation

- [Database Requirements](database-requirements.md)
- [Database Data Dictionary](database-dictionary.md)
- [Entity Relationship Diagram](database-erd.md)

## 12. Project Status

Database keys, constraints and indexes defined.

Next step: SQL Schema Development.

## 13. Author

Erick Malud
