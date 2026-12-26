
# FitForge — Fitness E-commerce System

**Train. Shop. Transform.**

## Project Overview

FitForge is a full-stack fitness e-commerce portfolio project designed to provide customers with exercise guidance, fitness products, and a seamless mobile shopping experience.

The system will include a cross-platform mobile application, a web-based admin dashboard, a REST API, and a relational database.

## Project Objectives

- Develop a cross-platform mobile application.
- Build a functional e-commerce system.
- Create an exercise information library.
- Develop a web-based administration dashboard.
- Implement secure user authentication.
- Integrate a test payment system.
- Demonstrate full-stack mobile application development skills.

## Planned Features

### Mobile Application

- Customer registration and login
- Home screen
- Exercise library
- Exercise details and instructions
- Product catalogue
- Product search and filtering
- Product details
- Shopping cart
- Checkout
- Stripe test payments
- Order history
- Customer profile

### Admin Panel

- Admin authentication
- Sales dashboard
- Product management
- Category management
- Exercise management
- Customer management
- Order management
- Payment records
- Sales analytics and reports

### Backend

- REST API
- User authentication and authorization
- Product and exercise CRUD operations
- Inventory management
- Order processing
- Payment integration
- Input validation
- Error handling

## Technology Stack

| Component | Technology |
| --- | --- |
| Mobile Application | React Native, Expo |
| Mobile Navigation | Expo Router |
| Admin Panel | React, Vite |
| Programming Language | TypeScript, JavaScript |
| Backend | Node.js, Express |
| Database | MariaDB |
| Database Server | XAMPP |
| Database Driver | mysql2 |
| Authentication | JWT, bcrypt |
| Payment | Stripe Test Mode |
| Analytics | Chart.js |
| API Testing | Postman |
| Version Control | Git, GitHub |
| Code Editor | Cursor / VS Code |

## Project Structure

    fitforge-ecommerce/
    ├── mobile-app/
    ├── admin-panel/
    ├── backend/
    ├── database/
    ├── documentation/
    ├── .gitignore
    └── README.md

## Development Roadmap

- [x] Step 1 — Planning and Project Setup
- [x] Step 2 — Database Design
- [ ] Step 3 — Backend Development
- [ ] Step 4 — Admin Panel Development
- [ ] Step 5 — Mobile Application Development
- [ ] Step 6 — Shopping and Payment Integration
- [ ] Step 7 — System Testing
- [ ] Step 8 — Portfolio Preparation

## Database Development

The FitForge relational database has been designed,
implemented, and tested using MariaDB.

### Database Overview

| Component | Total |
|---|---:|
| Database Tables | 15 |
| Primary Keys | 15 |
| Foreign Keys | 17 |
| Unique Constraints | 9 |
| CHECK Constraints | 15 |
| Database Indexes | 43 |
| Sample Data Records | 311 |
| Database Verification Checks | 66 |
| Passed Checks | 66 |
| Unresolved Failures | 0 |

### Database Documentation

- [Database Requirements](documentation/database-requirements.md)
- [Database Dictionary](documentation/database-dictionary.md)
- [Entity Relationship Diagram](documentation/database-erd.md)
- [Database Constraints](documentation/database-constraints.md)
- [Database Testing Report](documentation/database-testing-report.md)

### Database Scripts

- [Database Schema](database/schema.sql)
- [Sample Data](database/seed.sql)
- [Database Validation](database/validation.sql)
- [Constraint Tests](database/constraint-tests.sql)
- [Transaction Tests](database/transaction-tests.sql)
- [Security Tests](database/security-tests.sql)

The database passed all 66 planned verification checks
in the local development environment.

Application-level security, concurrent operations,
and API integration will be tested during backend
development.

## Backend Authentication

The FitForge backend implements a layered authentication
and authorization system using Node.js, Express.js,
MariaDB, bcrypt and JSON Web Tokens.

### Implemented Features

- Customer registration
- Customer and administrator login
- Bcrypt password hashing
- JWT access token generation and verification
- Authentication middleware
- Role-based access control (RBAC)
- Registration and login rate limiting
- Account status validation
- Protected user profile endpoint
- Secure local administrator setup
- Centralized API error handling

### Authentication API Endpoints

| Method | Endpoint | Access |
|---|---|---|
| POST | `/api/auth/register` | Public |
| POST | `/api/auth/login` | Public |
| GET | `/api/auth/me` | Authenticated |
| GET | `/api/auth/admin-check` | Admin only |

### Authentication Testing

| Test Suite | Passed |
|---|---:|
| Password Utility | 9/9 |
| JWT Utility | 10/10 |
| User Repository | 8/8 |
| Authentication Service | 13/13 |
| Registration API | 12/12 |
| Login API | 14/14 |
| Authentication Middleware | 12/12 |
| Role-Based Authorization | 12/12 |
| Authentication Integration | 8/8 |
| **Total** | **98/98** |

Administrator verification: **5/5 PASS**

### Running Backend Tests

From the project root:

```bash
cd backend
npm run db:check
npm run auth:test
```

### Local Administrator Setup

```bash
npm run auth:admin-setup
```

To verify an already configured administrator:

```bash
npm run auth:admin-check
```

Passwords are entered interactively and must not be
stored in source code or committed to Git.

### Security Audit

- Production dependencies: 0 vulnerabilities reported
- Development dependencies: 2 moderate findings remain open
- Environment secrets: excluded from Git tracking

The current implementation is intended for local portfolio
development rather than production deployment.

### Authentication Documentation

- [Authentication API Documentation](documentation/authentication-api.md)
- [Authentication Testing Report](documentation/authentication-testing-report.md)


## Project Status

Database development and validation completed.

The next development phase is Backend API Development.

### Completed Milestone

- Project planning and requirements
- Mobile application UI wireframe
- Admin panel UI wireframe
- Git and GitHub repository setup
- React Native and Expo environment setup
- React, Vite and TypeScript environment setup
- Node.js and Express backend setup
- Initial browser and iPhone testing
- Backend API health check
- Dependency security audit review

### Known Security Issues

- Mobile app: 3 moderate dependency vulnerabilities.
- Backend: 2 moderate development dependency vulnerabilities.
- Admin panel: 0 reported vulnerabilities.
- Backend production dependencies: 0 reported vulnerabilities.

Security issues will be reviewed again before production deployment.

### Next Milestone

Step 2 — Database Design

## Disclaimer

This project is developed for educational and portfolio purposes only.

All payment transactions will be conducted in a test environment. No real financial transactions will be processed.

## Author

Erick Malud
