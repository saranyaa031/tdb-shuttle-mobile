# TDB Shuttle Mobile

Travancore Devaswom Board pilgrim shuttle seat booking app.

This `main` branch contains the Flutter project setup and the in-memory mock API. Feature work lands through pull requests.

## Run

```bash
flutter pub get
flutter run
```

## Test

```bash
flutter analyze
flutter test
```

## Deep links

Android:

```bash
adb shell am start -a android.intent.action.VIEW -d "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

iOS simulator:

```bash
xcrun simctl openurl booted "tdbshuttle://trips?route=NLK-PMB&date=2026-12-27"
```

Selected route and date are restored after the app is killed and reopened. System back returns to the previous route/date query.

