# Catatan TOEFL

A Flutter app for recording TOEFL ITP practice results. It started in February 2025 as a layout and navigation assignment for the Platform-Based Applications (ABP) course, and has been developed into an app since December 2026.

The app is in Indonesian. The design borrows from the answer sheets of paper-based tests: the form is printed in pink ink, and your scores are the pencil marks.

| Home | Progress | Record a test | Dark mode |
|---|---|---|---|
| ![Home with the latest score marked on an answer sheet](docs/screenshots/beranda-light.png) | ![Score chart and the section to practise first](docs/screenshots/grafik-light.png) | ![Form with three scores and the total](docs/screenshots/catat-light.png) | ![Home in dark mode](docs/screenshots/beranda-dark.png) |

## Download

There is no release yet. Until then, an Android APK (`catatan-toefl-apk`) is attached to each run in the [Actions tab](https://github.com/rifkihariyanto25/flutter-toefl-tracker/actions). Downloading it requires a GitHub account.

## Features

- Record the Listening, Structure, and Reading scores of a TOEFL ITP Level 1 test; the total is worked out from them
- Scores outside the ranges ETS uses (31 to 68, or 67 for Reading) are refused
- See, edit, and delete past results, with undo after deleting
- Set a target score and an exam date; Home shows the points left and the days left
- A chart of every total score, and the section with the lowest average over the last three tests
- Light and dark mode, following the device
- Everything is stored on the device only, without an account or a server

## Tech Stack

- Flutter 3.50 or later (Dart 3.14)
- [material_ui](https://pub.dev/packages/material_ui)
- [shared_preferences](https://pub.dev/packages/shared_preferences)

## Project Structure

| Path | Contents |
|---|---|
| `lib/main.dart` | App and bottom navigation |
| `lib/theme.dart` | Colors, fonts, and component styles |
| `lib/test_result.dart` | Test result, score ranges, and total |
| `lib/profile.dart` | Name, target score, and exam date |
| `lib/app_store.dart` | Saving and loading results and the profile |
| `lib/widgets/` | Answer sheet, chart, and other shared parts |
| `lib/pages/` | One file per page |
| `test/` | Unit and widget tests |
| `tool/screenshots_test.dart` | Creates the screenshots above |

## Getting Started

Prerequisites: Flutter 3.50 or later, and an emulator or a device.

```bash
git clone https://github.com/rifkihariyanto25/flutter-toefl-tracker.git
cd flutter-toefl-tracker
flutter pub get
flutter run
```

## Tests

```bash
flutter analyze
flutter test
```

GitHub Actions runs both on every push and builds the APK. To publish a release with the APK and `docs/release-notes.md`, run the Release workflow from the Actions tab.

To update the screenshots:

```bash
flutter test --update-goldens tool/screenshots_test.dart
```

## Notes

- The results in the screenshots are sample data.
- Score ranges: [ETS, TOEFL ITP test content](https://www.ets.org/toefl/itp/test-content.html)
- Fonts: Archivo, [SIL Open Font License 1.1](assets/fonts/OFL.txt)
- TOEFL and TOEFL ITP are registered trademarks of ETS. This app is not made or endorsed by ETS.

## License

Copyright (c) 2025 Rifki Aditya Hariyanto. All rights reserved. See [LICENSE](LICENSE).
