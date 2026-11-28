# Habitly

A habit tracker built with Flutter. Check habits off each day, see current and best streaks, and a 7-day view per habit. Data is saved locally (shared_preferences), so it works offline and needs no account.

**Live demo (Flutter web):** https://mahmoud-y0usef.github.io/habitly/

## Screenshots

| Desktop | Phone |
|---|---|
| ![Desktop](screenshots/desktop.png) | ![Phone](screenshots/mobile.png) |

## Features

- Daily check-in with a progress ring for today
- Current streak (stays alive until the day ends) and best streak
- 7-day dot view per habit
- Add your own habits
- Persistent local storage

## Stack

Flutter 3.50 / Dart 3.14, Material 3 dark theme, `shared_preferences`. Streak logic is pure Dart in `lib/streak.dart` and unit tested.

## Run it

```bash
flutter pub get
flutter test              # 7 streak tests + 1 widget test
flutter run -d chrome
flutter build web --release --base-href /habitly/
```

The live demo is the web build served from `docs/` by GitHub Pages.

## Structure

- `lib/main.dart`: UI and persistence
- `lib/streak.dart`: streak and completion-rate logic
- `lib/habit.dart`: model and JSON
- `test/`: unit and widget tests
- `docs/`: web build for GitHub Pages
