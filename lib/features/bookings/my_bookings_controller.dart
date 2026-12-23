import 'package:flutter/foundation.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/time/ist_clock.dart';

class MyBookingsController extends ChangeNotifier {
  MyBookingsController({required ShuttleApi api, DateTime Function()? nowIst})
    : _api = api,
      _nowIst = nowIst ?? IstClock.now;

  final ShuttleApi _api;
  final DateTime Function() _nowIst;

  String phone = '';
  List<Booking> bookings = const [];
  bool loading = false;
  bool searched = false;
  String? error;
  String? validationError;
  String? cancelError;
  int _searchGeneration = 0;

  DateTime get nowIst => _nowIst();

  Future<void> search(String rawPhone) async {
    final generation = ++_searchGeneration;
    phone = rawPhone;
    searched = true;
    error = null;
    validationError = null;
    cancelError = null;
    if (!isValidIndianMobile(rawPhone)) {
      loading = false;
      bookings = const [];
      validationError = 'invalid-phone';
      notifyListeners();
      return;
    }
    loading = true;
    notifyListeners();
    try {
      final result = await _api.getBookings(rawPhone);
      if (generation != _searchGeneration) {
        return;
      }
      bookings = result;
    } catch (err) {
      if (generation != _searchGeneration) {
        return;
      }
      bookings = const [];
      error = err.toString();
    } finally {
      if (generation == _searchGeneration) {
        loading = false;
        notifyListeners();
      }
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
