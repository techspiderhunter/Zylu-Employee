# Zylu Employee Management Application

A full-stack **Employee Management** application built with **Laravel 12 (PHP)** and **Flutter (Material 3)**, supporting both **SQLite** and **MySQL/MariaDB** databases.

Employees who are **active** and have completed **strictly more than 5 years** with the organization are automatically **highlighted in green** in the UI with a `5+ Yrs Active` badge.

---

## App UI Preview

![Zylu Employee Management App UI](app-ui.jpeg)

---

## Key Features

- **Employee Directory & Summary Header**: Displays live counts for **Total**, **Active > 5 Yrs**, **Active**, and **Inactive** employees.
- **Automatic 5+ Year Active Highlighting**: Visually highlights qualifying employees in green (`Colors.green.shade50` card, green border, and `5+ Yrs Active` badge).
- **Search & Status Filtering**:
  - Real-time search across `name`, `email`, `department`, and `designation`.
  - Filter chips for **All**, **Active > 5 Yrs**, **Active**, and **Inactive**.
- **Full CRUD Operations**:
  - **Create** new employees via the `Add Employee` dialog with form validation and date picker.
  - **Update** employee details via the edit action on each card.
  - **Quick Status Toggle** (`Active` / `Inactive` switch) directly on each employee card.
  - **Delete** employees with a confirmation dialog.
- **Pull-to-Refresh & Error Handling**: Supports pull-to-refresh, app-bar refresh, loading indicators, and retry states on API errors.

---

## Tech Stack

| Layer | Technology |
| --- | --- |
| **Frontend** | Flutter (Material 3), Dart SDK `^3.10.4`, `http: ^1.6.0` |
| **Backend** | Laravel `^12.0`, PHP `^8.2` |
| **Database** | SQLite (default) or MySQL / MariaDB (`zylu_employee_management.sql` included) |
| **Testing** | PHPUnit `^11.5` (Backend), `flutter_test` & `flutter_lints` (Frontend) |

---

## Project Structure

```text
Zylu-Employee/
├── README.md                        # Complete project documentation & setup guide
├── app-ui.jpeg                      # Application UI screenshot
├── zylu_employee_management.sql     # MySQL/MariaDB database dump (schema + seed data)
├── backend/                         # Laravel 12 REST API
│   ├── app/
│   │   ├── Http/
│   │   │   ├── Controllers/Api/EmployeeController.php
│   │   │   └── Resources/EmployeeResource.php
│   │   └── Models/Employee.php
│   ├── database/
│   │   ├── migrations/2026_12_03_000001_create_employees_table.php
│   │   └── seeders/EmployeeSeeder.php
│   ├── routes/api.php
│   └── tests/Feature/EmployeeApiTest.php
└── frontend/                        # Flutter cross-platform application
    ├── lib/
    │   ├── main.dart
    │   ├── models/employee.dart
    │   ├── screens/employee_list_screen.dart
    │   ├── services/employee_api_service.dart
    │   └── widgets/
    │       ├── add_employee_dialog.dart
    │       └── employee_card.dart
    └── test/widget_test.dart
```

---

## Business Rule: 5+ Year Active Highlighting

Both the Laravel backend (`App\Models\Employee::isHighlighted()`) and Flutter frontend (`Employee.computeIsHighlighted()`) enforce the exact same rule.

An employee is highlighted in green (`is_highlighted = true`) if and only if:
1. `is_active` is `true`, **AND**
2. `joined_at` is **strictly more than 5 calendar years ago** (`joined_at + 5 years < today`).

### Seeded Dataset & Boundary Cases

`backend/database/seeders/EmployeeSeeder.php` seeds 9 realistic employees covering every boundary condition:
- **Active + > 5 years** (e.g., 5 yrs + 1 day, 5 yrs + 9 mos, 6+ yrs, 7+ yrs) → **Highlighted green**
- **Active + exactly 5 years** → **Not highlighted** (boundary check)
- **Active + < 5 years** → **Not highlighted**
- **Inactive + > 5 years** → **Not highlighted**
- **Inactive + < 5 years** → **Not highlighted**

---

## Database Schema (`employees`)

| Column | Type | Constraints |
| --- | --- | --- |
| `id` | `bigint unsigned` | Primary Key, Auto Increment |
| `name` | `varchar(120)` | Required |
| `email` | `varchar(255)` | Required, Unique |
| `department` | `varchar(80)` | Required |
| `designation` | `varchar(80)` | Required |
| `joined_at` | `date` | Required (`YYYY-MM-DD`, `<= today`) |
| `is_active` | `boolean` | Default `true` |
| `created_at` | `timestamp` | Nullable |
| `updated_at` | `timestamp` | Nullable |

---

## REST API Reference

Base URL: `http://127.0.0.1:8000/api`

| Method | Endpoint | Description | Query / Body Parameters |
| --- | --- | --- | --- |
| `GET` | `/employees` | List employees ordered by name | Optional query: `search` (matches name, email, department, designation), `status` (`all`, `highlighted`, `active`, `inactive`) |
| `POST` | `/employees` | Create a new employee | JSON body: `name`, `email`, `department`, `designation`, `joined_at` (`YYYY-MM-DD`, `<= today`), `is_active` (optional boolean, default `true`) |
| `PATCH` / `PUT` | `/employees/{id}` | Update an existing employee | JSON body (any subset of fields above) |
| `DELETE` | `/employees/{id}` | Delete an employee | Returns `204 No Content` |

### Sample `GET /api/employees` Response

```json
{
  "data": [
    {
      "id": 1,
      "name": "Mayank Sarathe",
      "email": "mayanksarathe@gmail.com",
      "department": "Engineering",
      "designation": "Software Engineer",
      "joined_at": "2019-08-04",
      "is_active": true,
      "years_of_service": 7.3,
      "is_highlighted": true,
      "created_at": "2026-12-04T11:00:00.000000Z",
      "updated_at": "2026-12-04T11:00:00.000000Z"
    }
  ],
  "meta": {
    "total": 9,
    "highlighted_count": 4
  }
}
```

---

## Prerequisites

Make sure the following tools are installed on your machine:

- **PHP** `>= 8.2` & **Composer**
- **Flutter SDK** (with Dart SDK `^3.10.4`)
- **Database**:
  - **SQLite3** (enabled by default in Laravel), **OR**
  - **MySQL / MariaDB** (e.g., via XAMPP) if you want to use `zylu_employee_management.sql`

---

## Complete Step-by-Step Run Guide

### Step 1: Navigate to the Project Directory

```bash
cd Zylu-Employee
```

---

### Step 2: Set Up & Run the Backend (Laravel API)

Move into the `backend` folder and install PHP dependencies:

```bash
cd backend
composer install
```

Create your `.env` file if it does not already exist and generate the app key:

```bash
cp .env.example .env
php artisan key:generate
```

Choose **one** of the database options below:

#### Option A: SQLite (Default & Fastest)

Ensure `backend/.env` has:

```env
DB_CONNECTION=sqlite
```

Create the SQLite file, run migrations, and seed the sample employees:

```bash
touch database/database.sqlite
php artisan migrate --seed
```

#### Option B: MySQL / MariaDB (using `zylu_employee_management.sql`)

1. Start **MySQL** (e.g., via XAMPP Control Panel).
2. Create a database named `zylu_employee_management` in phpMyAdmin or MySQL CLI and import the root SQL file:
   ```bash
   mysql -u root -e "CREATE DATABASE IF NOT EXISTS zylu_employee_management;"
   mysql -u root zylu_employee_management < ../zylu_employee_management.sql
   ```
3. Update `backend/.env` with your MySQL credentials:
   ```env
   DB_CONNECTION=mysql
   DB_HOST=127.0.0.1
   DB_PORT=3306
   DB_DATABASE=zylu_employee_management
   DB_USERNAME=root
   DB_PASSWORD=
   ```

#### Start the Laravel Development Server

- **For local desktop / web / iOS Simulator**:
  ```bash
  php artisan serve
  ```
- **For Android Emulator or a physical device on the same Wi-Fi/LAN**:
  ```bash
  php artisan serve --host=0.0.0.0 --port=8000
  ```

Verify the API is running by visiting `http://127.0.0.1:8000/api/employees` in your browser or with `curl`:

```bash
curl http://127.0.0.1:8000/api/employees
```

---

### Step 3: Set Up & Run the Frontend (Flutter App)

Open a **new terminal** window/tab, navigate to `frontend`, and install Flutter packages:

```bash
cd frontend
flutter pub get
```

Run the app on your target platform:

- **macOS / Web (Chrome) / iOS Simulator** (defaults to `http://127.0.0.1:8000/api`):
  ```bash
  flutter run
  ```
- **Android Emulator** (override the API URL to `10.0.2.2`, which maps to host `127.0.0.1`):
  ```bash
  flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api
  ```
- **Physical Android / iOS Device** (ensure Laravel is started with `--host=0.0.0.0` and use your computer's LAN IP):
  ```bash
  flutter run --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:8000/api
  ```

> **Note**: In `frontend/lib/services/employee_api_service.dart`, if `API_BASE_URL` is not passed via `--dart-define`, Android defaults to `http://192.168.138.93:8000/api` and all other platforms default to `http://127.0.0.1:8000/api`.

---

## Running Tests & Static Analysis

### Backend Tests (PHPUnit)

```bash
cd backend
php artisan test
```

### Frontend Analysis & Tests (Flutter)

```bash
cd frontend
flutter analyze
flutter test
```
