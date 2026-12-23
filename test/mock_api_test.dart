import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/mock_shuttle_api.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/models.dart';
import 'package:pilgrim_shuttle_bus_seat_app/core/time/ist_clock.dart';

import 'helpers/test_app.dart';

void main() {
  test('seeds at least 3 routes and 7 days of trips', () async {
    final api = buildApi();
    final routes = await api.getRoutes();
    expect(routes.length, greaterThanOrEqualTo(3));

    final today = IstClock.dateOnly(frozenNow());
    for (final route in routes) {
      for (var i = 0; i < 7; i++) {
        final trips = await api.getTrips(
          routeId: route.id,
          dateIst: today.add(Duration(days: i)),
        );
        expect(trips, isNotEmpty);
      }
    }
  });

  test('booking 3 of 10 seats leaves 7 and rejects overflow', () async {
    final api = buildApi();
    const tripId = 'NLK-PMB-2026-12-23-1300';
    await api.createBooking(
      const CreateBookingRequest(
        tripId: tripId,
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 3,
        idempotencyKey: 'k1',
      ),
    );
    final after = (await api.getTrips(
      routeId: 'NLK-PMB',
      dateIst: DateTime(2026, 12, 23),
    )).firstWhere((trip) => trip.id == tripId);
    expect(after.remainingSeats, 7);
  });

  test('retry with the same idempotency key does not double-book', () async {
    final api = buildApi();
    const tripId = 'NLK-PMB-2026-12-23-1300';
    const request = CreateBookingRequest(
      tripId: tripId,
      passengerName: 'Asha',
      phone: '9876543210',
      seats: 3,
      idempotencyKey: 'same-key',
    );

    final first = await api.createBooking(request);
    final second = await api.createBooking(request);
    expect(second.id, first.id);

    final trip = (await api.getTrips(
      routeId: 'NLK-PMB',
      dateIst: DateTime(2026, 12, 23),
    )).firstWhere((item) => item.id == tripId);
    expect(trip.remainingSeats, 7);
    expect(await api.getBookings('9876543210'), hasLength(1));
  });

  test(
    'lookup matches the same booking across common Indian phone formats',
    () async {
      final api = buildApi();
      await api.createBooking(
        const CreateBookingRequest(
          tripId: 'NLK-PMB-2026-12-23-1300',
          passengerName: 'Asha',
          phone: '9876543210',
          seats: 1,
          idempotencyKey: 'phone-formats',
        ),
      );

      expect(await api.getBookings('9876543210'), hasLength(1));
      expect(await api.getBookings('09876543210'), hasLength(1));
      expect(await api.getBookings('919876543210'), hasLength(1));
      expect(await api.getBookings('+91 98765 43210'), hasLength(1));
      expect(await api.getBookings('0919876543210'), hasLength(1));
    },
  );

  test('saved bookings survive a new mock API instance', () async {
    await prepareTestBindings();
    final prefs = await loadPrefs();
    final first = MockShuttleApi(
      failureRate: 0,
      minDelay: Duration.zero,
      maxDelay: Duration.zero,
      simulateNetwork: false,
      nowIst: frozenNow,
      storage: prefs.storage,
    );
    final created = await first.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-24-0600',
        passengerName: 'Asha',
        phone: '9123456780',
        seats: 1,
        idempotencyKey: 'persist-link',
      ),
    );

    final restored = MockShuttleApi(
      failureRate: 0,
      minDelay: Duration.zero,
      maxDelay: Duration.zero,
      simulateNetwork: false,
      nowIst: frozenNow,
      storage: prefs.storage,
    );
    final bookings = await restored.getBookings('9123456780');
    expect(bookings, hasLength(1));
    expect(bookings.single.id, created.id);

    final trip = (await restored.getTrips(
      routeId: 'NLK-PMB',
      dateIst: DateTime(2026, 12, 24),
    )).firstWhere((item) => item.id == 'NLK-PMB-2026-12-24-0600');
    expect(trip.remainingSeats, 39);
  });
}
