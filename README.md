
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
