# mobile_app

Flutter app for GigGuard.

## Create the project (once, during project setup)

From this folder:

```
flutter create --org com.gigguard --project-name gigguard .
flutter pub add fl_chart http provider shared_preferences firebase_messaging
flutter run
```

## Planned structure inside lib/

```
lib/
├── main.dart
├── config/       theme (green and off-white), API base URL
├── models/       Income, Expense, Invoice, Budget, SavingsGoal, Alert
├── services/     api_service.dart (calls the FastAPI backend), auth_service.dart
├── providers/    app state
├── screens/      login, signup_setup, home, add_entry, forecast,
│                 budgets, clients, alerts, analytics
└── widgets/      reusable cards, charts, switches, bottom nav
```

Screen designs will be kept in `docs/design/`.
