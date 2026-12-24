# Flutter Layout and Navigation

A Flutter app that extends the TOEFL results layout exercise with navigation between pages. It was an assignment for the Platform-Based Applications (ABP) course.

## Features

- TOEFL results and history page
- Page navigation using `Navigator`
- Swipeable Home, Email, and Profile pages using `PageView`
- Bottom navigation synchronized with the active page

## Tech Stack

- Flutter (Dart SDK 2.18 up to, but not including, 3.0)

## Project Structure

| Path | Contents |
|---|---|
| `lib/main.dart` | Test results page |
| `lib/page2.dart` | Swipeable pages and bottom navigation |

## Getting Started

Prerequisites: Flutter with a compatible Dart SDK.

```bash
git clone https://github.com/rifkihariyanto25/flutter-layout-navigation.git
cd flutter-layout-navigation
flutter pub get
flutter run
```

## Notes

- All test data is sample data written directly in `lib/main.dart`.

## License

Copyright (c) 2025 Rifki Aditya Hariyanto. All rights reserved. See [LICENSE](LICENSE).
