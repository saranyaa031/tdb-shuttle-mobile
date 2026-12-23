import '../../api/models.dart';
import '../time/ist_clock.dart';

/// P2 deep link for the main booking page: route and travel date.
String tripsDeepLink({required String routeId, required DateTime dateIst}) {
  return Uri(
    scheme: 'tdbshuttle',
    host: 'trips',
    queryParameters: {'route': routeId, 'date': IstClock.ymd(dateIst)},
  ).toString();
}

String bookingsLocation({String? phone, String? bookingId}) {
  final params = <String, String>{
    if (phone != null && phone.isNotEmpty) 'phone': normalizePhone(phone),
    if (bookingId != null && bookingId.isNotEmpty) 'id': bookingId,
  };
  if (params.isEmpty) {
    return '/bookings';
  }
  return Uri(path: '/bookings', queryParameters: params).toString();
}
