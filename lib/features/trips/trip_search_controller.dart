import 'package:flutter/foundation.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/time/ist_clock.dart';

class TripSearchController extends ChangeNotifier {
  TripSearchController({
    required ShuttleApi api,
    DateTime Function()? nowIst,
  }) : _api = api,
       _nowIst = nowIst ?? IstClock.now {
    selectedDate = IstClock.dateOnly(_nowIst());
  }

  final ShuttleApi _api;
  final DateTime Function() _nowIst;

  List<RouteInfo> routes = const [];
  List<Trip> trips = const [];
  String selectedRouteId = 'NLK-PMB';
  late DateTime selectedDate;
  bool loadingRoutes = false;
  bool loadingTrips = false;
  String? routesError;
  String? tripsError;

  DateTime get nowIst => _nowIst();

  List<DateTime> get availableDates {
    final today = IstClock.dateOnly(_nowIst());
    return List<DateTime>.generate(
      7,
      (index) => today.add(Duration(days: index)),
    );
  }

  Future<void> bootstrap() async {
    await loadRoutes();
    await loadTrips();
  }

  Future<void> loadRoutes() async {
    loadingRoutes = true;
    routesError = null;
    notifyListeners();
    try {
      routes = await _api.getRoutes();
    } catch (error) {
      routesError = error.toString();
      routes = const [];
    } finally {
      loadingRoutes = false;
      notifyListeners();
    }
  }

  Future<void> selectRoute(String routeId) async {
    selectedRouteId = routeId;
    await loadTrips();
  }

  Future<void> selectDate(DateTime date) async {
    selectedDate = IstClock.dateOnly(date);
    await loadTrips();
  }

  Future<void> loadTrips() async {
    loadingTrips = true;
    tripsError = null;
    notifyListeners();
    try {
      trips = await _api.getTrips(
        routeId: selectedRouteId,
        dateIst: selectedDate,
      );
    } catch (error) {
      trips = const [];
      tripsError = error.toString();
    } finally {
      loadingTrips = false;
      notifyListeners();
    }
  }
}
