# HarcamaTakip

A Turkish-language Flutter expense tracker for recording personal expenses and reviewing spending by month and category. The app uses Firebase Authentication for email/password accounts and Cloud Firestore for user-scoped expense records. The currently configured Firebase target is Android.

## Project Overview

HarcamaTakip provides a simple flow to sign in or create an account, record an expense, and review saved expenses. The home dashboard summarizes expenses for the current month, while the full expense list supports date-range filtering.

## Features

- Email/password registration and sign-in with Firebase Authentication
- Add, edit, and delete expense records
- Categorize expenses using the categories available in the app
- View the current month's total and per-category totals on the dashboard
- See recent expenses on the home screen
- Browse all expenses and filter them by a start and end date
- Turkish-language interface

## Screenshots

| Login / Register | Home Dashboard |
| --- | --- |
| ![Login and registration screen](screenshots/login.png) | ![Home dashboard with current-month and category totals](screenshots/home.png) |

| Add Expense | All Expenses |
| --- | --- |
| ![Add expense screen](screenshots/add_expense.png) | ![All expenses with date-range filters](screenshots/all_expenses.png) |

| Expense Actions |
| --- |
| ![Expense edit and delete actions](screenshots/expense_actions.png) |

All five images are unmodified screenshots captured from the Android emulator.

## Tech Stack

- Flutter
- Dart
- Firebase Authentication
- Cloud Firestore

## Project Structure

```text
.
├── .gitignore
├── README.md
├── firebase.json
├── pubspec.yaml
├── pubspec.lock
├── android/
│   └── app/
│       ├── build.gradle.kts
│       └── google-services.json
├── assets/
│   └── images/
├── screenshots/
│   ├── login.png
│   ├── home.png
│   ├── add_expense.png
│   ├── all_expenses.png
│   └── expense_actions.png
├── lib/
│   ├── expense.dart
│   ├── firebase_options.dart
│   ├── main.dart
│   └── screens/
│       ├── add_expense_screen.dart
│       ├── all_expenses_screen.dart
│       ├── home_screen.dart
│       └── login_screen.dart
└── test/
    ├── expense_test.dart
    └── widget_test.dart
```

## Firebase Configuration

The Android app initializes Firebase with `lib/firebase_options.dart` and the Google Services Gradle plugin, which reads `android/app/google-services.json`.

The Firebase configuration files in this archive use placeholders in place of the project API key. Run `flutterfire configure` for your own Firebase project before building or running the app.

To use your own Firebase project:

1. Create a Firebase project and register an Android app using the `applicationId` in `android/app/build.gradle.kts`.
2. Enable Email/Password under Firebase Authentication sign-in providers.
3. Create a Cloud Firestore database.
4. Install the Firebase CLI and FlutterFire CLI, then sign in to Firebase:

   ```bash
   npm install -g firebase-tools
   firebase login
   dart pub global activate flutterfire_cli
   ```

   From the project root, run `flutterfire configure` and select Android when prompted. This generates the platform options in `lib/firebase_options.dart` and Android client configuration at `android/app/google-services.json`, as configured in `firebase.json`.
5. Configure Firestore Security Rules so an authenticated user can access only their own user document and expenses.

The repository does not include a Firestore rules file. Do not put service-account private keys or other server credentials in the README or commit them to the repository. Firebase client configuration is project-specific; replace it with your own when setting up a fork. Non-Android targets are not configured in the current app.

## Installation and Setup

Requirements: Flutter with the Dart SDK version allowed by `pubspec.yaml` (`^3.11.5`), an Android SDK/device or emulator, and Node.js/npm if setting up Firebase CLI with the commands below.

```bash
git clone <your-repository-url>
cd harcama_takip
flutter pub get
flutter run
```

Before running, complete the Firebase setup above. To check the project locally:

```bash
flutter analyze --no-pub
flutter test --no-pub
```

## Firestore Data Structure

Each signed-in user's expenses are stored below their user ID:

```text
users/{uid}/expenses/{expenseId}
```

Each expense document contains:

| Field | Firestore type | Description |
| --- | --- | --- |
| `title` | String | Expense name |
| `amount` | Number | Expense amount |
| `date` | Timestamp | Expense date and time |
| `category` | String | Category selected in the app |

The app reads the signed-in user's `users/{uid}/expenses` subcollection and keeps the existing collection and document paths when creating, updating, and deleting records.

## Future Improvements

- Add a month selector to the dashboard
- Add currency and number formatting based on the device locale
- Add Firebase Emulator tests for authenticated Firestore operations
- Add export and backup options
- Add release-build signing and deployment guidance


