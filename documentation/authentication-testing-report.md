# FitForge Authentication Testing Report

**Project:** FitForge E-commerce System

**Author:** Erick Malud

**Version:** 1.0.0

**Date:** 26 December 2026

---

## 1. Executive Summary

The FitForge authentication module has completed its planned
local development testing phase.

All 98 automated authentication tests passed across nine
test suites.

The configured administrator account also passed five
separate interactive verification checks.

| Metric | Result |
|---|---:|
| Automated test suites | 9 |
| Automated tests | 98 |
| Passed | 98 |
| Failed | 0 |
| Pass rate | 100% |
| Admin verification checks | 5/5 PASS |
| Production dependency vulnerabilities reported | 0 |
| Development dependency vulnerabilities reported | 2 Moderate |

## 2. Testing Objectives

The objectives of authentication testing were to verify:

- Correct password validation and hashing
- JWT generation and verification
- Secure database access
- Customer registration
- Customer and administrator login
- Protected endpoint access
- Role-based authorization
- Account deactivation enforcement
- Authentication integration
- Database integrity following testing
- Dependency security findings
- Secret exclusion from Git tracking

## 3. Testing Environment

| Component | Configuration |
|---|---|
| Operating System | Windows |
| Runtime | Node.js v22.16.0 |
| Package Manager | npm v10.9.2 |
| API Framework | Express.js 5.3.0 |
| Database | MariaDB 10.4.24 |
| Database Name | fitforge_db |
| Database Engine | InnoDB |
| Database Timezone | UTC |
| SQL Mode | STRICT_TRANS_TABLES enabled |
| Password Library | bcryptjs 3.0.3 |
| JWT Library | jsonwebtoken 9.0.3 |
| Rate Limiting | express-rate-limit 8.7.6 |
| Testing Framework | Node.js strict assertions |

## 4. Automated Test Summary

| Test Suite | Total | Passed | Failed |
|---|---:|---:|---:|
| Password Utility | 9 | 9 | 0 |
| JWT Utility | 10 | 10 | 0 |
| User Repository | 8 | 8 | 0 |
| Authentication Service | 13 | 13 | 0 |
| Registration API | 12 | 12 | 0 |
| Login API | 14 | 14 | 0 |
| Authentication Middleware | 12 | 12 | 0 |
| Role-Based Authorization | 12 | 12 | 0 |
| Authentication Integration | 8 | 8 | 0 |
| **TOTAL** | **98** | **98** | **0** |

## 5. Password Utility Testing

The password utility test suite verified:

- Valid password acceptance
- Password hashing
- Correct password verification
- Incorrect password rejection
- Unique password salts
- Short password rejection
- Oversized password rejection
- UTF-8 byte-length validation
- Invalid password hash rejection

**Result: 9/9 PASS**

## 6. JWT Utility Testing

JWT testing covered:

- Token generation
- Valid token verification
- Invalid token rejection
- Modified signature rejection
- Expired token rejection
- Invalid issuer rejection
- Invalid audience rejection
- Invalid algorithm rejection
- Missing expiration rejection
- Invalid user ID rejection

**Result: 10/10 PASS**

## 7. User Repository Testing

Repository testing verified:

- User lookup by ID
- User lookup by email
- Non-existent user handling
- Parameterized SQL queries
- Customer creation
- Stored password verification
- Duplicate email rejection
- Transaction rollback

**Result: 8/8 PASS**

## 8. Authentication Service Testing

The authentication service was tested for registration,
password hashing, token issuance, duplicate email handling,
input validation, privilege escalation prevention, successful
login, failed login, inactive account restrictions, sensitive
field exclusion and transaction rollback.

**Result: 13/13 PASS**

## 9. Registration API Testing

| Test | Expected Result | Status |
|---|---|---|
| Successful registration | HTTP 201 | PASS |
| Valid access token | Valid JWT | PASS |
| Safe response | No password exposure | PASS |
| Database persistence | User stored | PASS |
| Duplicate email | HTTP 409 | PASS |
| Invalid email | HTTP 400 | PASS |
| Weak password | HTTP 400 | PASS |
| Unauthorized role | HTTP 400 | PASS |
| Unauthorized status | HTTP 400 | PASS |
| Malformed JSON | HTTP 400 | PASS |
| Rate limiting | HTTP 429 | PASS |
| Test account cleanup | No test record remains | PASS |

**Result: 12/12 PASS**

## 10. Login API Testing

| Test | Expected Result | Status |
|---|---|---|
| Customer login | HTTP 200 | PASS |
| Valid access token | Valid JWT | PASS |
| Safe response | No password exposure | PASS |
| Email normalization | Successful login | PASS |
| Admin login | HTTP 200 | PASS |
| Incorrect password | HTTP 401 | PASS |
| Unknown account | HTTP 401 | PASS |
| Inactive account | HTTP 401 | PASS |
| Invalid email | HTTP 400 | PASS |
| Missing password | HTTP 400 | PASS |
| Oversized password | HTTP 400 | PASS |
| Malformed JSON | HTTP 400 | PASS |
| Rate limiting | HTTP 429 | PASS |
| Test account cleanup | No test records remain | PASS |

**Result: 14/14 PASS**

## 11. Authentication Middleware Testing

Middleware testing verified:

- Valid token acceptance
- Sensitive data exclusion
- Missing authorization rejection
- Invalid authentication scheme rejection
- Malformed token rejection
- Modified token rejection
- Expired token rejection
- Bearer scheme normalization
- Current database information retrieval
- Inactive account rejection
- Deleted account rejection
- Test account cleanup

**Result: 12/12 PASS**

## 12. Role-Based Authorization Testing

| Test | Expected Result | Status |
|---|---|---|
| Admin access | HTTP 200 | PASS |
| Customer admin access | HTTP 403 | PASS |
| Missing token | HTTP 401 | PASS |
| Invalid token | HTTP 401 | PASS |
| Role spoofing | HTTP 403 | PASS |
| Shared authenticated access | HTTP 200 | PASS |
| Admin role removed | HTTP 403 | PASS |
| Inactive administrator | HTTP 401 | PASS |
| Deleted administrator | HTTP 401 | PASS |
| Safe response | Sensitive data excluded | PASS |
| Invalid role configuration | Configuration rejected | PASS |
| Test account cleanup | No test records remain | PASS |

**Result: 12/12 PASS**

## 13. Authentication Integration Testing

The complete customer authentication workflow was tested
against an isolated local HTTP server.

| Test | Status |
|---|---|
| Customer registration | PASS |
| Registration token access | PASS |
| Customer login and token issuance | PASS |
| Login token access | PASS |
| Admin access rejected | PASS |
| Inactive account tokens rejected | PASS |
| Inactive account login rejected | PASS |
| Database cleanup | PASS |

**Result: 8/8 PASS**

## 14. Administrator Account Verification

The existing inactive administrator account was activated
using a locally entered password.

The setup process verified password hashing and account
activation before performing API access checks.

The final interactive verification returned:

| Verification | Result |
|---|---|
| Administrator login | PASS |
| Administrator access token | PASS |
| Administrator identity | PASS |
| Administrator authorization | PASS |
| Sensitive data protection | PASS |

**Result: 5/5 PASS**

These checks are separate from the 98 automated tests.

## 15. Database Integrity Verification

The database connection was verified following completion
of automated authentication testing.

| Records | Expected | Actual | Status |
|---|---:|---:|---|
| Users | 6 | 6 | PASS |
| Products | 30 | 30 | PASS |
| Exercises | 40 | 40 | PASS |
| Orders | 10 | 10 | PASS |
| Inventory transactions | 66 | 66 | PASS |

Temporary test accounts were removed successfully.

The original record counts were preserved.

The existing administrator account was intentionally
changed from inactive to active during local setup.

## 16. Dependency Security Audit

### Production Dependencies

Command:

```powershell
npm audit --omit=dev
```

Observed result:

```text
found 0 vulnerabilities
```

### Full Dependency Audit

Command:

```powershell
npm audit
```

Observed result:

```text
2 moderate severity vulnerabilities
```

### Known Dependency Findings

The findings were reported in minimatch, a transitive
development dependency of nodemon.

| Advisory | Severity |
|---|---|
| GHSA-g3hv-75wg-m249 | Moderate |
| GHSA-c859-jr93-m5j4 | Moderate |

References:

- https://github.com/advisories/GHSA-g3hv-75wg-m249
- https://github.com/advisories/GHSA-c859-jr93-m5j4

The audit proposed a forced dependency change to nodemon.

This change was not applied during authentication testing
to avoid introducing an unreviewed compatibility change.

The findings remain open for dependency maintenance.

## 17. Git Security Verification

| Verification | Result |
|---|---|
| Environment file ignored | PASS |
| Environment file not tracked | PASS |
| Tracked working-tree whitespace check | PASS |
| Password and JWT secret excluded from public examples | Required |

The Git whitespace check produced Windows line-ending
conversion warnings, but no whitespace errors were reported.

The staged documentation and source changes will be reviewed
before committing.

## 18. Regression Testing

The final regression test command was:

```powershell
npm run auth:test
```

All nine automated test suites completed successfully.

The combined command stops if an individual test suite
returns a failure exit code.

## 19. Remaining Security Improvements

The following improvements remain outside the current
local authentication milestone:

- Multi-factor authentication
- Email verification
- Password recovery
- Token revocation
- Re-authentication after privilege elevation
- HTTPS production deployment
- Shared rate-limit storage
- Account-based login throttling
- Development dependency remediation
- Additional penetration and security testing

Passing the implemented tests does not establish that
the application is fully secure for production deployment.

## 20. Final Assessment

The planned authentication and authorization functionality
has passed the local development verification process.

**Automated tests: 98/98 PASS**

**Administrator verification: 5/5 PASS**

**Production dependency audit: 0 reported vulnerabilities**

**Development dependency audit: 2 moderate findings remain open**

The authentication module is ready for integration with
the next FitForge backend development modules.
