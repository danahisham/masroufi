# Masroufi

Masroufi is a Flutter expense tracker for Android and web. It supports English and Arabic, dark mode, and multiple display currencies.

## Features

- Record expenses with notes, create custom categories, and undo a deletion.
- Compare monthly spending with charts and six-month trends.
- Set an overall monthly goal and individual category goals.

## Phase 4 implementation

**Provider** keeps the screens in sync. `ExpenseProvider` listens for Firestore changes and updates totals, charts, goals, and category details. `AppSettings` saves the theme, language, and currency in SharedPreferences.

**Firebase** signs users in anonymously and restores the previous session when available. Each user's profile, categories, and expenses live under `users/{uid}/records`. A transaction creates the demo records once. The rules in `firestore.rules` restrict access to the matching signed-in user.

**Offline caching** lets users view previously loaded data and make changes while disconnected. Firestore stores pending writes locally and syncs them when connectivity returns. Browser persistence depends on available browser storage. Clearing app or browser data can remove access to the anonymous account.

## Run locally

Install Flutter with Dart 3.13.4 or a compatible newer Dart 3 version. For Android, start an emulator or connect a device. Use an internet connection for the first launch.

```sh
git clone https://github.com/danahisham/masroufi.git
cd masroufi
flutter pub get
flutter devices
flutter run
```

Choose the Android device when prompted. For web, run `flutter run -d chrome`.

The included Firebase client files point to `masroufi-9e583`. Running the app uses that live project. No Firebase administrator credentials are needed.

## Checks

```sh
flutter analyze
flutter test
```

Tests cover model serialization, saved settings, and Provider updates during deletion and undo with a simulated backend.
