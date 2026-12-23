import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/models.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/shuttle_api.dart';
import 'package:pilgrim_shuttle_bus_seat_app/features/bookings/my_bookings_controller.dart';

import 'helpers/test_app.dart';

class _CancelApi implements ShuttleApi {
  _CancelApi(this.inner);

  final ShuttleApi inner;
  bool failCancel = false;

  @override
  Future<List<RouteInfo>> getRoutes() => inner.getRoutes();

  @override
  Future<List<Trip>> getTrips({
    required String routeId,
    required DateTime dateIst,
  }) => inner.getTrips(routeId: routeId, dateIst: dateIst);

  @override
  Future<Booking> createBooking(CreateBookingRequest request) =>
      inner.createBooking(request);

  @override
  Future<List<Booking>> getBookings(String phone) => inner.getBookings(phone);

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    if (failCancel) {
      throw Exception('network');
    }
    return inner.cancelBooking(bookingId);
  }
}

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  test('optimistic cancel rolls back when the API fails', () async {
    final inner = buildApi();
    final api = _CancelApi(inner);
    final booking = await inner.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-23-1300',
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 2,
        idempotencyKey: 'c1',
      ),
    );

    final controller = MyBookingsController(api: api, nowIst: frozenNow);
    await controller.search('9876543210');
    api.failCancel = true;
    await controller.cancel(booking.id);

    expect(controller.bookings.single.status, BookingStatus.confirmed);
    expect(controller.cancelError, isNotNull);
  });

  testWidgets('lookup shows IST booking details and blocks departed cancel', (
    tester,
  ) async {
    final api = buildApi();
    await api.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-23-1300',
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 2,
        idempotencyKey: 'live',
      ),
    );

    await pumpApp(tester, api: api);
    await tester.tap(find.byKey(const Key('openBookings')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('lookupPhoneField')),
      '9876543210',
    );
    await tester.tap(find.byKey(const Key('searchBookings')));
    await tester.pumpAndSettle();

    expect(find.textContaining('IST'), findsWidgets);
    expect(find.textContaining('Confirmed'), findsOneWidget);

    await tester.tap(find.byKey(const Key('cancel-BKG-0001')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirmCancel')));
    await tester.pumpAndSettle();
    expect(find.textContaining('Cancelled'), findsOneWidget);
  });

  testWidgets('lookup finds a booking when the phone has a leading 0', (
    tester,
  ) async {
    final api = buildApi();
    await api.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-23-1300',
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 2,
        idempotencyKey: 'leading-zero',
      ),
    );

    await pumpApp(tester, api: api);
    await tester.tap(find.byKey(const Key('openBookings')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('lookupPhoneField')),
      '09876543210',
    );
    await tester.tap(find.byKey(const Key('searchBookings')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('booking-BKG-0001')), findsOneWidget);
    expect(find.byKey(const Key('noBookings')), findsNothing);
  });

  testWidgets('departed booking disables cancel and shows the reason', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 23, 10);
    final api = buildApi(nowIst: () => now);
    await api.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-23-1300',
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 2,
        idempotencyKey: 'departed-later',
      ),
    );
    now = DateTime(2026, 12, 23, 14);

    await pumpApp(tester, api: api, nowIst: () => now);
    await tester.tap(find.byKey(const Key('openBookings')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('lookupPhoneField')),
      '9876543210',
    );
    await tester.tap(find.byKey(const Key('searchBookings')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('departed-BKG-0001')), findsOneWidget);
    final cancel = tester.widget<TextButton>(
      find.byKey(const Key('cancel-BKG-0001')),
    );
    expect(cancel.onPressed, isNull);
  });
}
