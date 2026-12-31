# Catatan TOEFL

A Flutter app for recording TOEFL ITP practice results. It started in February 2025 as a layout and navigation assignment for the Platform-Based Applications (ABP) course, and has been developed into an app since December 2026.

The app is in progress. Score targets, a progress chart, and a new design come next.

## Features

- Record the Listening, Structure, and Reading scores of a TOEFL ITP Level 1 test; the total is worked out from them
- Scores outside the ranges ETS uses (31 to 68, or 67 for Reading) are refused
- See, edit, and delete past results, with undo after deleting
- Results are stored on the device only, without an account or a server

## Tech Stack

- Flutter 3.50 or later (Dart 3.14)
- [material_ui](https://pub.dev/packages/material_ui)
- [shared_preferences](https://pub.dev/packages/shared_preferences)

## Project Structure

| Path | Contents |
|---|---|
| `lib/main.dart` | App, theme, and bottom navigation |
| `lib/test_result.dart` | Test result, score ranges, and total |
| `lib/result_store.dart` | Saving and loading results |
| `lib/pages/` | One file per page |
| `test/` | Unit and widget tests |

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
