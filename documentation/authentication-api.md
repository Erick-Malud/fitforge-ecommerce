# FitForge Authentication API Documentation

**Project:** FitForge E-commerce System

**Author:** Erick Malud

**Version:** 1.0.0

**Last Updated:** 26 December 2026

---

## 1. Overview

The FitForge Authentication API provides customer registration,
user login, JWT-based authentication, and role-based authorization.

The authentication system supports two user roles:

- Customer
- Administrator

The API is designed to serve both the FitForge mobile application
and the web-based administration panel.

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| Node.js | Backend runtime |
| Express.js | REST API framework |
| MariaDB | User data storage |
| mysql2 | Database connectivity |
| bcryptjs | Password hashing |
| jsonwebtoken | JWT authentication |
| express-rate-limit | Request rate limiting |
| dotenv | Environment configuration |

## 3. Authentication Architecture

```mermaid
flowchart TD
    A[Mobile App / Admin Panel] --> B[Express API Routes]
    B --> C[Rate Limiting / Authentication Middleware]
    C --> D[Authentication Controller]
    D --> E[Authentication Service]
    E --> F[User Repository]
    F --> G[(MariaDB Database)]
    E --> H[Password Utility]
    E --> I[JWT Utility]
```

## 4. Base URL

Local development:

```http
http://127.0.0.1:5000
```

All authentication endpoints use the following prefix:

```http
/api/auth
```

## 5. API Endpoint Summary

| Method | Endpoint | Access | Description |
|---|---|---|---|
| POST | /api/auth/register | Public | Register a customer |
| POST | /api/auth/login | Public | Authenticate a user |
| GET | /api/auth/me | Authenticated | Retrieve current user |
| GET | /api/auth/admin-check | Admin only | Verify administrator access |

## 6. Customer Registration

### Endpoint

```http
POST /api/auth/register
```

### Request Headers

```http
Content-Type: application/json
```

### Request Body

```json
{
  "firstName": "John",
  "lastName": "Smith",
  "email": "john@example.com",
  "password": "YOUR_UNIQUE_TEST_PASSWORD",
  "phone": "0400000000"
}
```

The password shown above is a documentation placeholder.

### Input Requirements

| Field | Required | Validation |
|---|---|---|
| firstName | Yes | 1-100 characters |
| lastName | Yes | 1-100 characters |
| email | Yes | Valid basic email format, maximum 255 characters |
| password | Yes | Minimum 15 Unicode characters, maximum 72 UTF-8 bytes |
| phone | No | Maximum 30 characters |

Email addresses are trimmed and normalized to lowercase.

Role and status cannot be assigned by the client.

New accounts are automatically assigned:

- Role: customer
- Status: active

### Successful Response

HTTP 201 Created

```json
{
  "success": true,
  "message": "Customer registered successfully",
  "data": {
    "user": {
      "id": 100,
      "first_name": "John",
      "last_name": "Smith",
      "email": "john@example.com",
      "phone": "0400000000",
      "role": "customer",
      "status": "active",
      "created_at": "2026-12-26 00:00:00",
      "updated_at": "2026-12-26 00:00:00"
    },
    "accessToken": "<JWT_ACCESS_TOKEN>"
  }
}
```

The user ID, timestamps and token are illustrative.

### Error Responses

| Status | Description |
|---|---|
| 400 | Invalid registration data |
| 409 | Email address already registered |
| 429 | Registration rate limit exceeded |
| 500 | Internal server error |

## 7. User Login

### Endpoint

```http
POST /api/auth/login
```

### Request Body

```json
{
  "email": "john@example.com",
  "password": "YOUR_UNIQUE_TEST_PASSWORD"
}
```

### Successful Response

HTTP 200 OK

```json
{
  "success": true,
  "message": "Login successful",
  "data": {
    "user": {
      "id": 100,
      "first_name": "John",
      "last_name": "Smith",
      "email": "john@example.com",
      "phone": "0400000000",
      "role": "customer",
      "status": "active",
      "created_at": "2026-12-26 00:00:00",
      "updated_at": "2026-12-26 00:00:00"
    },
    "accessToken": "<JWT_ACCESS_TOKEN>"
  }
}
```

Both customers and administrators can use the login endpoint.

Inactive users cannot log in.

### Invalid Credentials

HTTP 401 Unauthorized

```json
{
  "success": false,
  "message": "Invalid email or password"
}
```

Incorrect passwords, unknown accounts and inactive accounts
return the same authentication error.

## 8. JWT Authentication

The API uses signed JSON Web Tokens for authentication.

| Setting | Value |
|---|---|
| Algorithm | HS256 |
| Token lifetime | 1 hour |
| Issuer | fitforge-api |
| Audience | fitforge-client |
| Subject | User ID |
| Token identifier | Unique JWT ID |

Protected endpoints require the Authorization header.

```http
Authorization: Bearer <JWT_ACCESS_TOKEN>
```

Token verification includes:

- Signature verification
- Algorithm validation
- Issuer validation
- Audience validation
- Expiration validation
- User identity validation
- Current account status verification

User roles and account status are retrieved from the database
rather than trusted from client requests.

## 9. Authenticated User Profile

### Endpoint

```http
GET /api/auth/me
```

### Access

Authenticated customers and administrators.

### Request Headers

```http
Authorization: Bearer <JWT_ACCESS_TOKEN>
```

### Successful Response

HTTP 200 OK

```json
{
  "success": true,
  "message": "Authenticated user retrieved successfully",
  "data": {
    "user": {
      "id": 100,
      "first_name": "John",
      "last_name": "Smith",
      "email": "john@example.com",
      "phone": "0400000000",
      "role": "customer",
      "status": "active",
      "created_at": "2026-12-26 00:00:00",
      "updated_at": "2026-12-26 00:00:00"
    }
  }
}
```

### Unauthorized Response

HTTP 401 Unauthorized

```json
{
  "success": false,
  "message": "Authentication required"
}
```

## 10. Administrator Authorization

### Endpoint

```http
GET /api/auth/admin-check
```

This endpoint verifies whether the authenticated user has
administrator privileges.

### Successful Response

HTTP 200 OK

```json
{
  "success": true,
  "message": "Admin access granted",
  "data": {
    "userId": 1,
    "role": "admin"
  }
}
```

### Forbidden Response

HTTP 403 Forbidden

```json
{
  "success": false,
  "message": "Access denied. Insufficient permissions"
}
```

## 11. Role-Based Access Control

| Endpoint | Guest | Customer | Admin |
|---|---|---|---|
| Registration | Allowed | Allowed | Allowed |
| Login | Allowed | Allowed | Allowed |
| User profile | Denied | Allowed | Allowed |
| Admin check | Denied | Denied | Allowed |

The reusable role authorization middleware supports:

- requireRoles("admin")
- requireRoles("customer")
- requireRoles("customer", "admin")

## 12. Rate Limiting

| Endpoint | Maximum requests | Time window |
|---|---:|---|
| Registration | 8 | 15 minutes |
| Login | 10 | 15 minutes |

Rate limits are applied per client IP address using an
in-memory store.

Requests exceeding the configured limit receive HTTP 429.

## 13. Security Controls

The authentication module implements:

- Bcrypt password hashing with cost factor 12
- Cryptographically generated JWT identifiers
- Parameterized SQL queries
- Password input validation
- Duplicate email prevention
- JWT signature and claim verification
- Role-based access control
- Current account status validation
- Registration and login rate limiting
- Sensitive field exclusion from API responses
- Cache-Control: no-store for authentication routes
- Generic credential failure messages
- Environment-based secret configuration
- Restricted local administrator provisioning

## 14. Administrator Account Setup

From the backend directory:

```powershell
npm run auth:admin-setup
```

This command activates the existing inactive administrator account.

The password is entered through a hidden interactive prompt
and stored as a bcrypt hash.

An already active administrator will not be overwritten.

To verify an existing administrator:

```powershell
npm run auth:admin-check
```

Actual passwords, JWT secrets and access tokens must never
be committed to version control.

Administrator activation is local database state and is not
included in the SQL seed file.

## 15. Running Authentication Tests

Run the complete automated authentication suite:

```powershell
npm run auth:test
```

Verify database connectivity:

```powershell
npm run db:check
```

Run the production dependency audit:

```powershell
npm audit --omit=dev
```

## 16. Known Limitations and Future Improvements

The current authentication system is intended for local
development and portfolio demonstration.

Future production improvements include:

- Multi-factor authentication for administrators
- Email verification
- Password reset and recovery
- Token revocation and advanced session management
- Re-authentication following privilege elevation
- HTTPS deployment
- Shared rate-limit storage
- Account-based login throttling
- Additional security monitoring and audit logging
- Registration responses that reduce account enumeration

## 17. Conclusion

The FitForge Authentication API provides the authentication
and authorization foundation required by the mobile application,
administration panel and future e-commerce modules.
