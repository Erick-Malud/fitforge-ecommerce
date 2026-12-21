
# FitForge — Database Requirements

## 1. Overview

The FitForge database is designed to support a full-stack
fitness e-commerce system, including a customer mobile
application, an administration dashboard, and a REST API.

## 2. Database Objectives

- Store customer and administrator information.
- Manage products and product categories.
- Store exercise content and instructions.
- Manage shopping carts and orders.
- Record test payment transactions.
- Track inventory changes.
- Support administration dashboards and sales reports.
- Maintain data integrity and security.

## 3. User Roles

### Customer

- Register and log in.
- Browse exercises and products.
- Manage shopping carts.
- Place orders.
- Complete test payments.
- View order history.
- Manage personal information and addresses.

### Administrator

- Manage products and categories.
- Manage exercise content.
- Manage customers and orders.
- Monitor inventory.
- View payment records.
- Generate sales reports.

## 4. Database Modules

1. User Management
2. Product Management
3. Exercise Management
4. Shopping Cart Management
5. Order Management
6. Payment Management
7. Inventory Management

## 5. Planned Database Tables

| Table | Purpose |
| --- | --- |
| users | Customer and administrator accounts |
| addresses | Customer shipping addresses |
| categories | Product categories |
| products | Product information and inventory |
| product_images | Product images |
| exercise_categories | Exercise categories |
| exercises | Exercise content and instructions |
| exercise_images | Exercise images |
| carts | Customer shopping carts |
| cart_items | Shopping cart products |
| orders | Customer orders |
| order_items | Ordered products and price snapshots |
| order_status_history | Order status changes |
| payments | Test payment transactions |
| inventory_transactions | Inventory movement history |

## 6. Business Rules

- Each user must have a unique email address.
- Passwords must be securely hashed.
- Users must have role-based access permissions.
- Each product must have a unique SKU.
- Product prices must be non-negative.
- Stock quantities must be non-negative.
- Products may have multiple images.
- Exercises may have multiple images.
- Customers may have multiple shipping addresses.
- Each customer may have one active shopping cart.
- Shopping carts may contain multiple products.
- Orders must not exceed available stock.
- Order items must retain historical purchase prices.
- Orders must retain shipping address snapshots.
- Raw card information must never be stored.
- Order status changes must be recorded.
- Inventory changes must be recorded.
- Products referenced by orders must not be hard deleted.
- All monetary values use AUD.
- Payments must use Stripe Test Mode only.

## 7. Database Configuration

| Setting | Value |
| --- | --- |
| Database Engine | MariaDB 10.4.24 |
| Database Name | fitforge_db |
| Host | 127.0.0.1 |
| Port | 3306 |
| Database User | fitforge_user |
| Character Set | utf8mb4 |
| Collation | utf8mb4_unicode_ci |
| Storage Engine | InnoDB |
| Currency | AUD |
| Time Storage | UTC |
| Database Driver | mysql2 |
| Environment | Local Development |

## 8. Security Requirements

- Use a dedicated database user.
- Apply least-privilege database permissions.
- Store credentials in environment variables.
- Use parameterized SQL queries.
- Validate incoming API data.
- Implement role-based authorization.
- Use transactions for order and inventory operations.
- Never commit database credentials to GitHub.

## 9. Project Status

Database requirements defined.

Next step: Database Tables and Columns.

## 10. Author

Erick Malud
