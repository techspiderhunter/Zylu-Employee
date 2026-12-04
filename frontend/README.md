# Zylu Employee App (Flutter)

Cross-platform Flutter frontend for the **Zylu Employee Management** application. It connects to the Laravel REST API in `../backend` and visually highlights **active** employees who have completed **strictly more than 5 years** with the organization in **green**.

---

## Features

- **Summary Header**: Live counts for **Total**, **Active > 5 Yrs**, **Active**, and **Inactive** employees.
- **Green Tenure Highlighting**: Automatically highlights cards in green (`Colors.green.shade50` background, `Colors.green.shade400` border, and `5+ Yrs Active` badge) when `is_active == true` and `joined_at + 5 years < today`.
- **Search & Filter**: Search by name, email, department, or designation, and filter by `All`, `Active > 5 Yrs`, `Active`, or `Inactive`.
- **Full Employee CRUD**:
  - **Create**: `+ Add Employee` floating action button with form validation and date picker.
  - **Edit**: Edit button on each employee card to update details.
  - **Toggle Active**: Switch on each card to toggle `is_active` via `PATCH /api/employees/{id}`.
  - **Delete**: Delete button with confirmation dialog.
- **Pull-to-Refresh & Error Handling**: Refresh button, pull-to-refresh, loading indicator, empty state, and retry action on network errors.

---

## Project Structure

```text
frontend/
├── lib/
│   ├── main.dart                         # App entry point & Material 3 theme
│   ├── models/employee.dart              # Employee model & 5-year highlight logic
│   ├── screens/employee_list_screen.dart # Main list, search, filters, CRUD handlers
│   ├── services/employee_api_service.dart# HTTP client for Laravel /api/employees
│   └── widgets/
│       ├── add_employee_dialog.dart      # Shared Add / Edit employee form dialog
│       └── employee_card.dart            # Employee card with green highlight & actions
└── test/
    └── widget_test.dart                  # Unit & widget tests (business rule + UI CRUD)
```

---

## API Configuration

`EmployeeApiService.resolveDefaultBaseUrl()` selects the API base URL automatically:

- **macOS / iOS Simulator / Web / Linux / Windows**: `http://127.0.0.1:8000/api`
- **Android Emulator**: `http://10.0.2.2:8000/api`
- **Custom / Physical Device** (pass your machine's LAN IP):
  ```bash
  flutter run --dart-define=API_BASE_URL=http://<YOUR_LAN_IP>:8000/api
  ```

> **Backend for physical devices**: Start Laravel bound to all interfaces so your phone on the same Wi-Fi can reach it:
> ```bash
> cd ../backend
> php artisan serve --host=0.0.0.0 --port=8000
> ```

---

## Setup & Commands

```bash
cd frontend
flutter pub get
flutter run
```

### Static Analysis & Tests

```bash
flutter analyze
flutter test
```

### Android Build Notes

- `android/app/src/main/AndroidManifest.xml` includes `INTERNET` permission and `android:usesCleartextTraffic="true"` for local `http://` API development.
- `android/app/build.gradle.kts` is pinned to `ndkVersion = "29.0.14033849"` and `gradle-8.14-all.zip` in `android/gradle/wrapper/gradle-wrapper.properties`.
