# Liyana Mart – Expense Tracker – System Architecture

## Overview

```
┌─────────────────────────────────────────────────────────────────────────────┐
│                          FLUTTER APP (Client)                                │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │ Presentation│  │   Domain    │  │    Data     │  │ Services / Utils    │ │
│  │ (screens,   │  │ (entities,  │  │ (models,    │  │ (API client,        │ │
│  │  providers) │  │  usecases)  │  │  repos)     │  │  secure storage)    │ │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └──────────┬──────────┘ │
└─────────┼────────────────┼────────────────┼───────────────────┼────────────┘
          │                │                │                   │
          └────────────────┴────────────────┴───────────────────┘
                                    │
                                    │ HTTPS + JWT
                                    ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                        REST API (Pure PHP)                                   │
│  ┌─────────────┐  ┌─────────────┐  ┌─────────────┐  ┌─────────────────────┐ │
│  │ api/        │  │ middleware/ │  │ controllers/│  │ models/             │ │
│  │ (routes)    │──│ (auth,      │──│ (auth,      │──│ (User, Expense,      │ │
│  │             │  │  role check)│  │  expense)   │  │  Category)           │ │
│  └──────┬──────┘  └──────┬──────┘  └──────┬──────┘  └──────────┬──────────┘ │
│         │                │                │                     │           │
│  ┌──────┴────────────────┴────────────────┴─────────────────────┴──────┐   │
│  │ config/  database/  helpers/ (JWT, sanitize, CORS, rate limit)       │   │
│  └────────────────────────────────────┬────────────────────────────────┘   │
└────────────────────────────────────────┼────────────────────────────────────┘
                                         │ PDO, prepared statements
                                         ▼
┌─────────────────────────────────────────────────────────────────────────────┐
│                          MySQL Database                                      │
│  users | categories | expenses | income                                      │
└─────────────────────────────────────────────────────────────────────────────┘
```

---

## 1. Authentication Flow

```
User                Flutter App              PHP API                 MySQL
  │                      │                      │                      │
  │  Enter email,        │                      │                      │
  │  phone, password     │                      │                      │
  │─────────────────────>│                      │                      │
  │                      │  POST /register.php  │                      │
  │                      │  {email,phone,pwd}   │                      │
  │                      │─────────────────────>│                      │
  │                      │                      │  hash password       │
  │                      │                      │  generate 6-digit OTP│
  │                      │                      │  set otp_expiry       │
  │                      │                      │  INSERT user         │
  │                      │                      │  (role=restricted)    │
  │                      │                      │─────────────────────>│
  │                      │                      │  send OTP email       │
  │                      │                      │  send OTP SMS         │
  │                      │  {success, user_id}  │                      │
  │                      │<─────────────────────│                      │
  │  Navigate to OTP     │                      │                      │
  │  Screen              │                      │                      │
```

---

## 2. OTP Verification Flow

```
User                Flutter App              PHP API                 MySQL
  │                      │                      │                      │
  │  Enter 6-digit OTP    │                      │                      │
  │  (or Skip / Resend)  │                      │                      │
  │─────────────────────>│                      │                      │
  │                      │  POST verify_otp.php │                      │
  │                      │  {user_id, otp}     │                      │
  │                      │─────────────────────>│                      │
  │                      │                      │  SELECT user         │
  │                      │                      │  check otp_code       │
  │                      │                      │  check otp_expiry    │
  │                      │                      │─────────────────────>│
  │                      │                      │  UPDATE role=verified│
  │                      │                      │  is_verified=1        │
  │                      │                      │  generate JWT       │
  │                      │  {token, role}       │                      │
  │                      │<─────────────────────│                      │
  │  Store token & role  │  → Home (verified)   │                      │
  │  Enable Add Expense  │                      │                      │
```

**Skip flow:** User taps "Skip For Now" → Flutter goes to Home without calling verify_otp → role stays `restricted` (from register). No token from verify; user can still login later with login.php and get token with role=restricted.

---

## 3. Role System Flow

```
                    ┌──────────────────────────────────────┐
                    │            ROLE CHECK                 │
                    │  (Backend middleware / Flutter UI)   │
                    └────────────────┬─────────────────────┘
                                     │
              ┌──────────────────────┼──────────────────────┐
              │                      │                      │
              ▼                      ▼                      ▼
     ┌─────────────────┐   ┌─────────────────┐   ┌─────────────────┐
     │    verified      │   │   restricted     │   │  invalid token  │
     │  - Full CRUD     │   │  - View only     │   │  - 401 → Login   │
     │  - Add/Edit/     │   │  - No add/edit/  │   │                  │
     │    Delete        │   │    delete        │   │                  │
     │  - Edit profile  │   │  - Greyed UI     │   │                  │
     └─────────────────┘   │  - 403 on API    │   └─────────────────┘
                           └─────────────────┘
```

- **Backend:** Before add/update/delete expense (and optionally profile), middleware reads `role` from JWT. If `role !== 'verified'` → return `403 Forbidden`.
- **Flutter:** Store `role` (e.g. from login/verify response). In UI, disable buttons and show snackbar when restricted user tries to add/edit/delete.

---

## 4. Auto Login Flow

```
App Start
    │
    ▼
Read token + role from SecureStorage / SharedPreferences
    │
    ├── No token or empty
    │       └──► Navigate to Login (or Register)
    │
    └── Token exists
            │
            ▼
    Optional: GET /validate_token.php (or decode JWT client-side check expiry)
            │
            ├── Valid (or not expired)
            │       └──► Navigate to Home (with stored role)
            │
            └── Invalid / Expired
                    └──► Clear storage → Navigate to Login
```

---

## 5. Token Validation Flow

```
Flutter                          PHP API
   │                                 │
   │  Request with header            │
   │  Authorization: Bearer <JWT>    │
   │────────────────────────────────>│
   │                                 │
   │                     middleware: extract token
   │                     → verify signature
   │                     → check expiry
   │                     → get user_id, role
   │                                 │
   │  ├── Valid   → proceed to controller, return 200 + data
   │  └── Invalid → 401 Unauthorized, body: { error: "Invalid token" }
```

---

## Data Flow Diagram (Text)

```
[REGISTRATION]
  User Input (name, email, phone, password)
       → Flutter (validate)
       → POST /register.php
       → PHP: hash password, gen OTP, save user (role=restricted), send OTP (email+SMS)
       → Response: { success, user_id }
       → Flutter: go to OTP Screen

[OTP SCREEN]
  Option A: Enter OTP → POST /verify_otp.php → PHP: validate OTP & expiry → set verified, role=verified → return JWT
       → Flutter: save token + role → Home (verified)
  Option B: Resend → POST /resend_otp.php → PHP: new OTP, update expiry, send again
  Option C: Skip → Flutter: go to Home (role remains restricted from register; no token until login)

[LOGIN]
  User Input (email, password)
       → POST /login.php
       → PHP: password_verify, generate JWT (user_id, role, exp)
       → Response: { token, role, user }
       → Flutter: save token + role in SecureStorage → Home

[PROTECTED REQUEST]
  Flutter: attach header "Authorization: Bearer <token>"
       → PHP: middleware validates JWT → inject user_id, role
       → If add/update/delete expense and role != verified → 403
       → Else: controller runs, PDO prepared statements → MySQL
       → JSON response

[AUTO LOGIN ON APP START]
  Flutter: read token from storage
       → If no token or invalid/expired → Login screen
       → If valid (client-side expiry check or /validate_token) → Home
```

---

## Technology Summary

| Layer        | Technology                          |
|-------------|--------------------------------------|
| Client      | Flutter (Clean Architecture), Provider, http, flutter_secure_storage, shared_preferences, intl, fl_chart |
| API         | Pure PHP 7.4+, PDO, JSON, JWT (manual or library) |
| Database    | MySQL 5.7+ (InnoDB, indexes, FK, cascade) |
| Auth        | JWT (user_id, role, exp), password_hash/password_verify |
| OTP         | 6-digit, 5-min expiry, Email + SMS (configurable) |

This document is the single source of truth for the Expense Tracker system architecture and flows.
