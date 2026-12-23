# TDB Shuttle Mobile

Travancore Devaswom Board pilgrim shuttle seat booking app. The backend is an in-memory mock API with simulated delay and a 20% failure rate.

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

After a booking, pilgrims can share a booking link on WhatsApp or copy it:

```text
tdbshuttle://bookings?phone=9876543210&id=BKG-0001
```

The phone that made the booking keeps it after the app is closed, so opening the link on that same phone shows the booking again.

Android:

```bash
adb shell am start -a android.intent.action.VIEW -d "tdbshuttle://bookings?phone=9876543210&id=BKG-0001"
```

Kill and reopen on Android:

```bash
adb shell am force-stop com.tdb.pilgrim_shuttle_bus_seat_app
adb shell monkey -p com.tdb.pilgrim_shuttle_bus_seat_app -c android.intent.category.LAUNCHER 1
```

Selected route, date, and language are restored after process death.

## Time zone

Departure times, trip dates, and “departed” checks use India Standard Time (Asia/Kolkata, UTC+05:30) regardless of the device time zone.

## Mock API

`lib/api/mock_shuttle_api.dart` is a local mock. Bookings are kept in memory and also saved on the device so lookup still works after the app is closed. It implements:

- `getRoutes()`
- `getTrips(routeId, dateIst)`
- `createBooking(request)` with an `idempotencyKey` so retries cannot double-book
- `getBookings(phone)`
- `cancelBooking(bookingId)`

Seeded routes: `NLK-PMB`, `PMB-NLK`, `ERM-PMB`. Each route has 7 days of trips, including full and already-departed services. One trip each day (`13:00` today on every route) starts with 10 seats so the booking remainder can be checked.

## Pull requests

- P1: https://github.com/saranyaa031/tdb-shuttle-mobile/pull/1
- P2: https://github.com/saranyaa031/tdb-shuttle-mobile/pull/2
- P3: https://github.com/saranyaa031/tdb-shuttle-mobile/pull/3
- P4: https://github.com/saranyaa031/tdb-shuttle-mobile/pull/4
- P5: https://github.com/saranyaa031/tdb-shuttle-mobile/pull/5
