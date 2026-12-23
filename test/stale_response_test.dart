import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/models.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/shuttle_api.dart';
import 'package:pilgrim_shuttle_bus_seat_app/core/storage/app_prefs.dart';
import 'package:pilgrim_shuttle_bus_seat_app/features/trips/trip_search_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _GatedApi implements ShuttleApi {
  final Map<String, Completer<List<Trip>>> gates = {};

  @override
  Future<List<RouteInfo>> getRoutes() async => const [
    RouteInfo(
      id: 'NLK-PMB',
      nameEn: 'Nilakkal → Pamba',
      nameMl: 'നിലയ്ക്കൽ → പമ്പ',
    ),
    RouteInfo(
      id: 'PMB-NLK',
      nameEn: 'Pamba → Nilakkal',
      nameMl: 'പമ്പ → നിലയ്ക്കൽ',
    ),
  ];

  @override
  Future<List<Trip>> getTrips({
    required String routeId,
    required DateTime dateIst,
  }) {
    final gate = Completer<List<Trip>>();
    gates[routeId] = gate;
    return gate.future;
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) {
    throw UnimplementedError();
  }

  @override
  Future<List<Booking>> getBookings(String phone) {
    throw UnimplementedError();
  }

  @override
  Future<Booking> cancelBooking(String bookingId) {
    throw UnimplementedError();
  }
}

Trip _trip(String routeId) {
  return Trip(
    id: '$routeId-trip',
    routeId: routeId,
    departureIst: DateTime(2026, 12, 23, 13),
    capacity: 10,
    remainingSeats: 10,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stale trip responses do not overwrite the current route', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await AppPrefs.load();
    final api = _GatedApi();
    final controller = TripSearchController(
      api: api,
      prefs: prefs,
      nowIst: () => DateTime(2026, 12, 23, 10),
    );

    final first = controller.loadTrips();
    await Future<void>.delayed(Duration.zero);
    expect(api.gates.containsKey('NLK-PMB'), isTrue);

    final second = controller.selectRoute('PMB-NLK');
    await Future<void>.delayed(Duration.zero);
    expect(api.gates.containsKey('PMB-NLK'), isTrue);

    api.gates['PMB-NLK']!.complete([_trip('PMB-NLK')]);
    await second;
    expect(controller.trips.single.routeId, 'PMB-NLK');

    api.gates['NLK-PMB']!.complete([_trip('NLK-PMB')]);
    await first;
    expect(controller.selectedRouteId, 'PMB-NLK');
    expect(controller.trips.single.routeId, 'PMB-NLK');
  });
}
