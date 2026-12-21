
# FitForge — Entity Relationship Diagram

## 1. Overview

The FitForge relational database consists of 15 tables
organized into seven functional modules.

The database supports customer accounts, product management,
exercise content, shopping carts, orders, test payments,
and inventory management.

## 2. Entity Relationship Diagram

```mermaid
erDiagram

    users ||--o{ addresses : has
    users ||--o| carts : owns
    users ||--o{ orders : places

    categories ||--o{ products : contains
    products ||--o{ product_images : has

    carts ||--o{ cart_items : contains
    products ||--o{ cart_items : added_to

    orders ||--o{ order_items : contains
    products ||--o{ order_items : purchased_in

    orders ||--o{ payments : has
    orders ||--o{ order_status_history : tracks
    users o|--o{ order_status_history : changes

    products ||--o{ inventory_transactions : tracks
    orders o|--o{ inventory_transactions : generates
    users o|--o{ inventory_transactions : performs

    exercise_categories ||--o{ exercises : contains
    exercises ||--o{ exercise_images : has

    users {
        int id PK
        varchar first_name
        varchar last_name
        varchar email UK
        varchar password_hash
        enum role
        enum status
    }

    addresses {
        int id PK
        int user_id FK
        varchar recipient_name
        varchar address_line_1
        varchar suburb
        varchar state
        varchar postcode
        boolean is_default
    }

    categories {
        int id PK
        varchar name
        varchar slug UK
        enum status
    }

    products {
        int id PK
        int category_id FK
        varchar name
        varchar slug UK
        varchar sku UK
        decimal price
        int stock_quantity
        int reserved_quantity
        enum status
    }

    product_images {
        int id PK
        int product_id FK
        varchar image_url
        boolean is_primary
        int sort_order
    }

    exercise_categories {
        int id PK
        varchar name
        varchar slug UK
        enum status
    }

    exercises {
        int id PK
        int category_id FK
        varchar name
        text instructions
        enum difficulty
        varchar equipment
        varchar video_url
    }

    exercise_images {
        int id PK
        int exercise_id FK
        varchar image_url
        int sort_order
    }

    carts {
        int id PK
        int user_id FK, UK
        datetime created_at
        datetime updated_at
    }

    cart_items {
        int id PK
        int cart_id FK
        int product_id FK
        int quantity
    }

    orders {
        int id PK
        int user_id FK
        varchar order_number UK
        decimal subtotal
        decimal shipping_fee
        decimal discount_amount
        decimal total_amount
        char currency
        enum status
        varchar shipping_address_line_1
        datetime created_at
    }

    order_items {
        int id PK
        int order_id FK
        int product_id FK
        varchar product_name
        varchar product_sku
        int quantity
        decimal unit_price
        decimal line_total
    }

    order_status_history {
        int id PK
        int order_id FK
        int changed_by FK
        enum old_status
        enum new_status
        datetime created_at
    }

    payments {
        int id PK
        int order_id FK
        varchar provider
        varchar transaction_id UK
        decimal amount
        decimal refunded_amount
        enum status
        datetime paid_at
    }

    inventory_transactions {
        int id PK
        int product_id FK
        int order_id FK
        int performed_by FK
        enum transaction_type
        int quantity_change
        int stock_before
        int stock_after
        int reserved_before
        int reserved_after
    }
```

## 3. Relationship Summary

| Parent | Child | Cardinality |
| --- | --- | --- |
| users | addresses | One-to-many |
| users | carts | One-to-zero-or-one |
| users | orders | One-to-many |
| categories | products | One-to-many |
| products | product_images | One-to-many |
| carts | cart_items | One-to-many |
| products | cart_items | One-to-many |
| orders | order_items | One-to-many |
| products | order_items | One-to-many |
| orders | payments | One-to-many |
| orders | order_status_history | One-to-many |
| users | order_status_history | Optional actor |
| products | inventory_transactions | One-to-many |
| orders | inventory_transactions | Optional order |
| users | inventory_transactions | Optional actor |
| exercise_categories | exercises | One-to-many |
| exercises | exercise_images | One-to-many |

## 4. Design Principles

- Every table has a primary key.
- Foreign keys maintain referential integrity.
- Each customer can have one reusable cart.
- Cart items resolve the many-to-many relationship
  between carts and products.
- Order items resolve the many-to-many relationship
  between orders and products.
- Historical order prices and shipping addresses are retained.
- Multiple payment attempts can belong to one order.
- Inventory movements are recorded separately.
- Automated system actions may have no associated user.
- Inventory adjustments may have no associated order.
- Exercise content is managed independently from shopping.
- Database operations must support transactions.

## 5. Related Documentation

- [Database Requirements](database-requirements.md)
- [Database Data Dictionary](database-dictionary.md)

The diagram shows selected attributes for readability.
The complete column definitions are maintained in the
Database Data Dictionary.

## 6. Project Status

Entity relationships defined.

Next step: Primary Keys, Foreign Keys and Constraints.

## 7. Author

Erick Malud
