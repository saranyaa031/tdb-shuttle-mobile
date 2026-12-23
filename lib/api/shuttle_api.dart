import 'models.dart';

abstract class ShuttleApi {
  Future<List<RouteInfo>> getRoutes();

  Future<List<Trip>> getTrips({
    required String routeId,
    required DateTime dateIst,
  });

  Future<Booking> createBooking(CreateBookingRequest request);

  Future<List<Booking>> getBookings(String phone);

  Future<Booking> cancelBooking(String bookingId);
}
