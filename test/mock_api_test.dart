import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/mock_shuttle_api.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/models.dart';
import 'package:pilgrim_shuttle_bus_seat_app/core/time/ist_clock.dart';

DateTime frozenNow() => DateTime(2026, 12, 23, 10);

MockShuttleApi buildApi() {
  return MockShuttleApi(
    failureRate: 0,
    minDelay: Duration.zero,
    maxDelay: Duration.zero,
    simulateNetwork: false,
    nowIst: frozenNow,
  );
}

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
    final before = (await api.getTrips(
      routeId: 'NLK-PMB',
      dateIst: DateTime(2026, 12, 23),
    )).firstWhere((trip) => trip.id == tripId);
    expect(before.remainingSeats, 10);

    await api.createBooking(
      const CreateBookingRequest(
        tripId: tripId,
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 3,
      ),
    );

    final after = (await api.getTrips(
      routeId: 'NLK-PMB',
      dateIst: DateTime(2026, 12, 23),
    )).firstWhere((trip) => trip.id == tripId);
    expect(after.remainingSeats, 7);

    expect(
      () => api.createBooking(
        const CreateBookingRequest(
          tripId: tripId,
          passengerName: 'Asha',
          phone: '9876543210',
          seats: 8,
        ),
      ),
      throwsA(isA<Exception>()),
    );
  });
}
