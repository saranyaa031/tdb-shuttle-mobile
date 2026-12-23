import 'dart:convert';
import 'dart:math';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/time/ist_clock.dart';
import 'api_exception.dart';
import 'models.dart';
import 'shuttle_api.dart';

/// In-memory stand-in for the TDB shuttle backend.
///
/// Each call waits 200–1500 ms and fails at [failureRate] (default 20%).
/// [createBooking] is idempotent on [CreateBookingRequest.idempotencyKey]:
/// a retry after a lost response returns the original booking and does not
/// decrement seats a second time.
///
/// When [storage] is provided, bookings are saved on the device so a shared
/// booking link can reopen them after the app process is closed.
class MockShuttleApi implements ShuttleApi {
  MockShuttleApi({
    this.failureRate = 0.2,
    this.minDelay = const Duration(milliseconds: 200),
    this.maxDelay = const Duration(milliseconds: 1500),
    Random? random,
    DateTime Function()? nowIst,
    this.simulateNetwork = true,
    SharedPreferences? storage,
  }) : _random = random ?? Random(),
       _nowIst = nowIst ?? IstClock.now,
       _storage = storage {
    _seed();
    _restore();
  }

  static const _storageKey = 'mockShuttleBookings';

  final double failureRate;
  final Duration minDelay;
  final Duration maxDelay;
  final bool simulateNetwork;
  final Random _random;
  final DateTime Function() _nowIst;
  final SharedPreferences? _storage;

  final List<RouteInfo> _routes = const [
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
    RouteInfo(
      id: 'ERM-PMB',
      nameEn: 'Erumeli → Pamba',
      nameMl: 'എരുമേലി → പമ്പ',
    ),
  ];

  final Map<String, Trip> _trips = {};
  final Map<String, Booking> _bookings = {};
  final Map<String, Booking> _bookingsByIdempotencyKey = {};
  int _bookingSeq = 1;

  DateTime get nowIst => _nowIst();

  void _seed() {
    final today = IstClock.dateOnly(nowIst);
    const hours = [6, 9, 13, 17];

    for (final route in _routes) {
      for (var dayOffset = 0; dayOffset < 7; dayOffset++) {
        final day = today.add(Duration(days: dayOffset));
        for (var i = 0; i < hours.length; i++) {
          final hour = hours[i];
          final id =
              '${route.id}-${IstClock.ymd(day)}-${hour.toString().padLeft(2, '0')}00';
          final capacity = (dayOffset == 0 && hour == 13) ? 10 : 40;
          var remaining = capacity;
          if (hour == 17 && dayOffset.isEven) {
            remaining = 0;
          } else if (hour == 9) {
            remaining = capacity > 4 ? capacity - 4 : 0;
          }
          _trips[id] = Trip(
            id: id,
            routeId: route.id,
            departureIst: DateTime(day.year, day.month, day.day, hour),
            capacity: capacity,
            remainingSeats: remaining,
          );
        }
      }
    }
  }

  Future<void> _simulateNetwork() async {
    if (!simulateNetwork) {
      return;
    }
    final minMs = minDelay.inMilliseconds;
    final maxMs = maxDelay.inMilliseconds;
    final span = max(0, maxMs - minMs);
    final delayMs = minMs + (span == 0 ? 0 : _random.nextInt(span + 1));
    await Future<void>.delayed(Duration(milliseconds: delayMs));
    if (_random.nextDouble() < failureRate) {
      throw ApiException('Network unavailable');
    }
  }

  Trip _requireTrip(String tripId) {
    final trip = _trips[tripId];
    if (trip == null) {
      throw ApiException('Trip not found');
    }
    return trip;
  }

  @override
  Future<List<RouteInfo>> getRoutes() async {
    await _simulateNetwork();
    return List<RouteInfo>.unmodifiable(_routes);
  }

  @override
  Future<List<Trip>> getTrips({
    required String routeId,
    required DateTime dateIst,
  }) async {
    await _simulateNetwork();
    final day = IstClock.dateOnly(dateIst);
    final trips =
        _trips.values
            .where(
              (trip) =>
                  trip.routeId == routeId &&
                  trip.dateIst.year == day.year &&
                  trip.dateIst.month == day.month &&
                  trip.dateIst.day == day.day,
            )
            .map((trip) => trip.copyWith())
            .toList()
          ..sort((a, b) => a.departureIst.compareTo(b.departureIst));
    return trips;
  }

  @override
  Future<Booking> createBooking(CreateBookingRequest request) async {
    await _simulateNetwork();

    if (request.idempotencyKey.trim().isEmpty) {
      throw ApiException('Idempotency key is required');
    }

    final existing = _bookingsByIdempotencyKey[request.idempotencyKey];
    if (existing != null) {
      return existing;
    }

    final name = request.passengerName.trim();
    final phone = normalizePhone(request.phone);
    if (name.length < 2) {
      throw ApiException('Passenger name is required');
    }
    if (!isValidIndianMobile(phone)) {
      throw ApiException('Invalid phone number');
    }
    if (request.seats < 1) {
      throw ApiException('Seat count must be at least 1');
    }

    final trip = _requireTrip(request.tripId);
    if (trip.isDeparted(nowIst)) {
      throw ApiException('Trip has already departed');
    }
    if (request.seats > trip.remainingSeats) {
      throw ApiException('Not enough seats remaining');
    }

    _trips[trip.id] = trip.copyWith(
      remainingSeats: trip.remainingSeats - request.seats,
    );

    final booking = Booking(
      id: 'BKG-${_bookingSeq.toString().padLeft(4, '0')}',
      tripId: trip.id,
      routeId: trip.routeId,
      dateIst: trip.dateIst,
      departureIst: trip.departureIst,
      passengerName: name,
      phone: phone,
      seats: request.seats,
      status: BookingStatus.confirmed,
    );
    _bookingSeq += 1;
    _bookings[booking.id] = booking;
    _bookingsByIdempotencyKey[request.idempotencyKey] = booking;
    await _persist();
    return booking;
  }

  @override
  Future<List<Booking>> getBookings(String phone) async {
    await _simulateNetwork();
    final normalized = normalizePhone(phone);
    final matches =
        _bookings.values
            .where((booking) => booking.phone == normalized)
            .map((booking) => booking.copyWith())
            .toList()
          ..sort((a, b) => a.departureIst.compareTo(b.departureIst));
    return matches;
  }

  @override
  Future<Booking> cancelBooking(String bookingId) async {
    await _simulateNetwork();
    final booking = _bookings[bookingId];
    if (booking == null) {
      throw ApiException('Booking not found');
    }
    if (booking.status == BookingStatus.cancelled) {
      return booking;
    }
    if (booking.isDeparted(nowIst)) {
      throw ApiException('Departed trips cannot be cancelled');
    }

    final trip = _requireTrip(booking.tripId);
    _trips[trip.id] = trip.copyWith(
      remainingSeats: trip.remainingSeats + booking.seats,
    );
    final cancelled = booking.copyWith(status: BookingStatus.cancelled);
    _bookings[booking.id] = cancelled;
    await _persist();
    return cancelled;
  }

  void _restore() {
    final raw = _storage?.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return;
    }
    final Object? decoded;
    try {
      decoded = jsonDecode(raw);
    } on FormatException {
      return;
    }
    if (decoded is! Map) {
      return;
    }
    final data = Map<String, dynamic>.from(decoded);
    final bookings = data['bookings'];
    if (bookings is List) {
      for (final item in bookings) {
        if (item is! Map) {
          continue;
        }
        final booking = _bookingFromJson(Map<String, dynamic>.from(item));
        if (booking == null) {
          continue;
        }
        _bookings[booking.id] = booking;
        if (booking.status == BookingStatus.confirmed) {
          final trip = _trips[booking.tripId];
          if (trip != null) {
            final remaining = trip.remainingSeats - booking.seats;
            _trips[trip.id] = trip.copyWith(
              remainingSeats: remaining < 0 ? 0 : remaining,
            );
          }
        }
      }
    }
    final idempotency = data['idempotency'];
    if (idempotency is Map) {
      idempotency.forEach((key, value) {
        final booking = _bookings[value];
        if (key is String && booking != null) {
          _bookingsByIdempotencyKey[key] = booking;
        }
      });
    }
    final seq = data['bookingSeq'];
    if (seq is int && seq > _bookingSeq) {
      _bookingSeq = seq;
    } else {
      for (final booking in _bookings.values) {
        final number = int.tryParse(booking.id.replaceFirst('BKG-', ''));
        if (number != null && number >= _bookingSeq) {
          _bookingSeq = number + 1;
        }
      }
    }
  }

  Future<void> _persist() async {
    final storage = _storage;
    if (storage == null) {
      return;
    }
    final payload = <String, dynamic>{
      'bookingSeq': _bookingSeq,
      'bookings': [
        for (final booking in _bookings.values) _bookingToJson(booking),
      ],
      'idempotency': {
        for (final entry in _bookingsByIdempotencyKey.entries)
          entry.key: entry.value.id,
      },
    };
    await storage.setString(_storageKey, jsonEncode(payload));
  }
}

Map<String, dynamic> _bookingToJson(Booking booking) {
  return {
    'id': booking.id,
    'tripId': booking.tripId,
    'routeId': booking.routeId,
    'departureIst': booking.departureIst.toIso8601String(),
    'passengerName': booking.passengerName,
    'phone': booking.phone,
    'seats': booking.seats,
    'status': booking.status.name,
  };
}

Booking? _bookingFromJson(Map<String, dynamic> json) {
  final id = json['id'];
  final tripId = json['tripId'];
  final routeId = json['routeId'];
  final departureRaw = json['departureIst'];
  final passengerName = json['passengerName'];
  final phone = json['phone'];
  final seats = json['seats'];
  final statusRaw = json['status'];
  if (id is! String ||
      tripId is! String ||
      routeId is! String ||
      departureRaw is! String ||
      passengerName is! String ||
      phone is! String ||
      seats is! int ||
      statusRaw is! String) {
    return null;
  }
  final departureIst = DateTime.tryParse(departureRaw);
  if (departureIst == null) {
    return null;
  }
  return Booking(
    id: id,
    tripId: tripId,
    routeId: routeId,
    dateIst: DateTime(departureIst.year, departureIst.month, departureIst.day),
    departureIst: departureIst,
    passengerName: passengerName,
    phone: phone,
    seats: seats,
    status: statusRaw == BookingStatus.cancelled.name
        ? BookingStatus.cancelled
        : BookingStatus.confirmed,
  );
}
