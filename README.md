# Zylu Employee Management Application

A specification-driven full-stack **Employee Management** application built with **Laravel (PHP)** and **Flutter**, using **SQLite** by default.

Employees who are **active** and have completed **strictly more than 5 years** with the organization are automatically **highlighted in green** in the UI.

---

## Project Structure

```text
zylu-employee-management/
├── SPEC.md          # Formal specification (domain model, business rules, API contract, UI spec)
├── README.md        # Setup & run instructions
├── backend/         # Laravel 12 REST API + SQLite database + PHPUnit tests
└── frontend/        # Flutter 3.38+ cross-platform app + unit/widget tests
```

---

## Prerequisites

- **PHP** `>= 8.2` & **Composer**
- **Flutter SDK** `>= 3.38`
- **SQLite3** (or MySQL/PostgreSQL if configured in `backend/.env`)

---

## 1. Run the Backend (Laravel)

```bash
cd backend
composer install
cp .env.example .env            # if .env does not already exist
php artisan key:generate        # if APP_KEY is empty
touch database/database.sqlite  # if database.sqlite does not exist
php artisan migrate --seed
php artisan serve
```

The API will be available at `http://127.0.0.1:8000/api/employees`.

### Backend Tests
```bash
cd backend
php artisan test
```

---

## 2. Run the Frontend (Flutter)

```bash
cd frontend
flutter pub get
flutter run
```

> **Note on API Base URL**:
> - **macOS / Web / iOS Simulator**: defaults to `http://127.0.0.1:8000/api`
> - **Android Emulator**: defaults to `http://10.0.2.2:8000/api`
> - **Custom URL** (e.g., physical device):
>   ```bash
>   flutter run --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:8000/api
>   ```

### Frontend Static Analysis & Tests
```bash
cd frontend
flutter analyze
flutter test
```

---

## Business Rule Summary

An employee is highlighted in green if and only if:
1. `is_active` is `true`, **AND**
2. `joined_at` is **strictly more than 5 years ago** (`joined_at + 5 years < today`).

The seeded dataset (`backend/database/seeders/EmployeeSeeder.php`) includes examples for all boundary cases:
- Active + > 5 years (highlighted green)
- Active + exactly 5 years (not highlighted)
- Active + < 5 years (not highlighted)
- Inactive + > 5 years (not highlighted)
- Inactive + < 5 years (not highlighted)
