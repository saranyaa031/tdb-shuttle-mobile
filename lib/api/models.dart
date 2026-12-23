enum BookingStatus { confirmed, cancelled }

class RouteInfo {
  const RouteInfo({
    required this.id,
    required this.nameEn,
    required this.nameMl,
  });

  final String id;
  final String nameEn;
  final String nameMl;

  String nameFor(String languageCode) => languageCode == 'ml' ? nameMl : nameEn;
}

class Trip {
  const Trip({
    required this.id,
    required this.routeId,
    required this.departureIst,
    required this.capacity,
    required this.remainingSeats,
  });

  final String id;
  final String routeId;
  final DateTime departureIst;
  final int capacity;
  final int remainingSeats;

  DateTime get dateIst =>
      DateTime(departureIst.year, departureIst.month, departureIst.day);

  bool get isFull => remainingSeats <= 0;

  bool isDeparted(DateTime nowIst) => !departureIst.isAfter(nowIst);

  bool canBook(DateTime nowIst) => !isFull && !isDeparted(nowIst);

  Trip copyWith({int? remainingSeats}) {
    return Trip(
      id: id,
      routeId: routeId,
      departureIst: departureIst,
      capacity: capacity,
      remainingSeats: remainingSeats ?? this.remainingSeats,
    );
  }
}

class Booking {
  const Booking({
    required this.id,
    required this.tripId,
    required this.routeId,
    required this.dateIst,
    required this.departureIst,
    required this.passengerName,
    required this.phone,
    required this.seats,
    required this.status,
  });

  final String id;
  final String tripId;
  final String routeId;
  final DateTime dateIst;
  final DateTime departureIst;
  final String passengerName;
  final String phone;
  final int seats;
  final BookingStatus status;

  bool isDeparted(DateTime nowIst) => !departureIst.isAfter(nowIst);

  Booking copyWith({BookingStatus? status}) {
    return Booking(
      id: id,
      tripId: tripId,
      routeId: routeId,
      dateIst: dateIst,
      departureIst: departureIst,
      passengerName: passengerName,
      phone: phone,
      seats: seats,
      status: status ?? this.status,
    );
  }
}

class CreateBookingRequest {
  const CreateBookingRequest({
    required this.tripId,
    required this.passengerName,
    required this.phone,
    required this.seats,
    required this.idempotencyKey,
  });

  final String tripId;
  final String passengerName;
  final String phone;
  final int seats;
  final String idempotencyKey;
}

String normalizePhone(String input) {
  var digits = input.replaceAll(RegExp(r'\D'), '');
  while (digits.length > 10) {
    if (digits.startsWith('0091')) {
      digits = digits.substring(4);
      continue;
    }
    if (digits.startsWith('91')) {
      digits = digits.substring(2);
      continue;
    }
    if (digits.startsWith('0')) {
      digits = digits.substring(1);
      continue;
    }
    break;
  }
  return digits;
}

bool isValidIndianMobile(String input) {
  return RegExp(r'^[6-9]\d{9}$').hasMatch(normalizePhone(input));
}
