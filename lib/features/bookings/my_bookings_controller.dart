import 'package:flutter/foundation.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/time/ist_clock.dart';

class MyBookingsController extends ChangeNotifier {
  MyBookingsController({
    required ShuttleApi api,
    DateTime Function()? nowIst,
  }) : _api = api,
       _nowIst = nowIst ?? IstClock.now;

  final ShuttleApi _api;
  final DateTime Function() _nowIst;

  String phone = '';
  List<Booking> bookings = const [];
  bool loading = false;
  bool searched = false;
  String? error;
  String? cancelError;

  DateTime get nowIst => _nowIst();

  Future<void> search(String rawPhone) async {
    phone = rawPhone;
    loading = true;
    searched = true;
    error = null;
    cancelError = null;
    notifyListeners();
    try {
      bookings = await _api.getBookings(rawPhone);
    } catch (err) {
      bookings = const [];
      error = err.toString();
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<void> cancel(String bookingId) async {
    cancelError = null;
    final index = bookings.indexWhere((booking) => booking.id == bookingId);
    if (index < 0) {
      return;
    }
    final original = bookings[index];
    if (original.isDeparted(nowIst)) {
      cancelError = 'departed';
      notifyListeners();
      return;
    }

    bookings = [
      for (final booking in bookings)
        if (booking.id == bookingId)
          booking.copyWith(status: BookingStatus.cancelled)
        else
          booking,
    ];
    notifyListeners();

    try {
      final cancelled = await _api.cancelBooking(bookingId);
      bookings = [
        for (final booking in bookings)
          if (booking.id == bookingId) cancelled else booking,
      ];
    } catch (err) {
      bookings = [
        for (final booking in bookings)
          if (booking.id == bookingId) original else booking,
      ];
      cancelError = err.toString();
    }
    notifyListeners();
  }
}
