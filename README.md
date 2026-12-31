# Catatan TOEFL

A Flutter app for recording TOEFL ITP practice results. It started in February 2025 as a layout and navigation assignment for the Platform-Based Applications (ABP) course, and has been developed into an app since December 2026.

The app is in progress: so far it has the project foundation and the Home and History tabs. Recording results comes next.

## Tech Stack

- Flutter 3.50 or later (Dart 3.14)
- [material_ui](https://pub.dev/packages/material_ui)

## Project Structure

| Path | Contents |
|---|---|
| `lib/main.dart` | App, theme, and bottom navigation |
| `lib/pages/` | One file per page |
| `test/` | Widget tests |

## Getting Started

```bash
git clone https://github.com/rifkihariyanto25/flutter-layout-navigation.git
cd flutter-layout-navigation
flutter pub get
flutter run
```

## Tests

```bash
flutter analyze
flutter test
```

GitHub Actions runs both on every push and builds an Android APK, which is attached to each run as `catatan-toefl-apk`.

## License

Copyright (c) 2025 Rifki Aditya Hariyanto. All rights reserved. See [LICENSE](LICENSE).
