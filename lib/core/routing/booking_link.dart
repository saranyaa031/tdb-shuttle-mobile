import '../../api/models.dart';

String bookingDeepLink({required String phone, String? bookingId}) {
  final params = <String, String>{
    'phone': normalizePhone(phone),
    if (bookingId != null && bookingId.isNotEmpty) 'id': bookingId,
  };
  return Uri(
    scheme: 'tdbshuttle',
    host: 'bookings',
    queryParameters: params,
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
