# HarcamaTakip

A minimalist Flutter expense-tracking application with Firebase Authentication and Cloud Firestore.

## Features

- Email and password registration and login
- Add, edit, and delete expenses
- Store each user's expenses under their own Firestore user document
- View expenses and filter them by date
- Monthly expense overview
- Turkish localization and a soft, pastel visual design

## Tech Stack

- Flutter / Dart
- Firebase Authentication
- Cloud Firestore

## Project Setup

1. Install Flutter and configure an Android development environment.
2. Clone this repository.
3. Install dependencies:

   ```bash
   flutter pub get
   ```

4. Create or select your own Firebase project.
5. Enable **Email/Password** under Firebase Authentication.
6. Create a Cloud Firestore database.
7. Configure Firebase for this Flutter project with FlutterFire CLI:

   ```bash
   dart pub global activate flutterfire_cli
   flutterfire configure
   ```

   This generates the `lib/firebase_options.dart` file and the required platform configuration files for your Firebase project. Do not use another developer's Firebase credentials.

8. Apply secure Firestore Security Rules before running the app. Users should only be able to read and write documents inside their own `users/{userId}` path. Do not use public read/write rules.

9. Run the app:

   ```bash
   flutter run
   ```

## Firestore Data Structure

The app stores expense records in the following structure:

```text
users/{userId}/expenses/{expenseId}
```

Each expense contains a title, amount, date, and category.

## Notes

- Firebase configuration files are intentionally excluded from this repository. Configure the app with your own Firebase project using the steps above.
- Never commit service-account files, private keys, signing credentials, or other secrets.
- This project is a personal development project and may require further testing and improvements.
