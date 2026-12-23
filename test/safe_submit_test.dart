import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/models.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/shuttle_api.dart';

import 'helpers/test_app.dart';

class _CountingApi implements ShuttleApi {
  _CountingApi(this.inner);

  final ShuttleApi inner;
  int createCalls = 0;
  bool failNextCreate = false;
  Completer<void>? gate;

  @override
  Future<List<RouteInfo>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips({
    required String routeId,
    required DateTime dateIst,
  }) => inner.getTrips(routeId: routeId, dateIst: dateIst);

  @override
  Future<Booking> createBooking(CreateBookingRequest request) async {
    createCalls += 1;
    if (gate != null) {
      await gate!.future;
    }
    if (failNextCreate) {
      failNextCreate = false;
      throw Exception('timeout');
    }
    return inner.createBooking(request);
  }

  @override
  Future<List<Booking>> getBookings(String phone) => inner.getBookings(phone);

  @override
  Future<Booking> cancelBooking(String bookingId) =>
      inner.cancelBooking(bookingId);
}

Future<void> _openBookingForm(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('trip-NLK-PMB-2026-12-23-1300')));
  await tester.pumpAndSettle();
  await tester.enterText(find.byKey(const Key('nameField')), 'Asha Nair');
  await tester.enterText(find.byKey(const Key('phoneField')), '9876543210');
  await tester.enterText(find.byKey(const Key('seatsField')), '2');
}

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  testWidgets('double tap while a request is in flight submits only once', (
    tester,
  ) async {
    final inner = buildApi();
    final api = _CountingApi(inner)..gate = Completer<void>();
    await pumpApp(tester, api: api);
    await _openBookingForm(tester);

    await tester.tap(find.byKey(const Key('submitBooking')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('submitBooking')));
    await tester.pump();

    expect(api.createCalls, 1);

    api.gate!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('bookingSuccess')), findsOneWidget);
  });

  testWidgets(
    'failed submit keeps form values and retry does not double-book',
    (tester) async {
      final inner = buildApi();
      final api = _CountingApi(inner)..failNextCreate = true;
      await pumpApp(tester, api: api);
      await _openBookingForm(tester);

      await tester.tap(find.byKey(const Key('submitBooking')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('bookingError')), findsOneWidget);
      expect(find.text('Asha Nair'), findsOneWidget);
      expect(find.text('9876543210'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);

      await tester.tap(find.byKey(const Key('submitBooking')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('bookingSuccess')), findsOneWidget);

      final trip = (await inner.getTrips(
        routeId: 'NLK-PMB',
        dateIst: DateTime(2026, 12, 23),
      )).firstWhere((item) => item.id == 'NLK-PMB-2026-12-23-1300');
      expect(trip.remainingSeats, 8);
      expect(await inner.getBookings('9876543210'), hasLength(1));
    },
  );
}
