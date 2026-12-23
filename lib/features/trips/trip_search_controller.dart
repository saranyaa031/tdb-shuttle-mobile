import 'package:flutter/foundation.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/storage/app_prefs.dart';
import '../../core/time/ist_clock.dart';

class TripSearchController extends ChangeNotifier {
  TripSearchController({
    required ShuttleApi api,
    required AppPrefs prefs,
    DateTime Function()? nowIst,
  }) : _api = api,
       _prefs = prefs,
       _nowIst = nowIst ?? IstClock.now {
    selectedDate = IstClock.dateOnly(_nowIst());
    selectedRouteId = prefs.routeId ?? 'NLK-PMB';
    final restoredDate = IstClock.parseYmd(prefs.dateYmd);
    if (restoredDate != null && _isBookableDate(restoredDate)) {
      selectedDate = restoredDate;
    }
  }

  final ShuttleApi _api;
  final AppPrefs _prefs;
  final DateTime Function() _nowIst;

  int _loadGeneration = 0;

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

  Future<void> bootstrap({String? routeQuery, String? dateQuery}) async {
    applyQuery(routeQuery: routeQuery, dateQuery: dateQuery);
    await _persist();
    await loadRoutes();
    await loadTrips();
  }

  void applyQuery({String? routeQuery, String? dateQuery}) {
    var changed = false;
    if (routeQuery != null &&
        routeQuery.isNotEmpty &&
        routeQuery != selectedRouteId) {
      selectedRouteId = routeQuery;
      changed = true;
    }
    final parsed = IstClock.parseYmd(dateQuery);
    if (parsed != null && _isBookableDate(parsed) && parsed != selectedDate) {
      selectedDate = parsed;
      changed = true;
    }
    if (changed) {
      _loadGeneration += 1;
      notifyListeners();
    }
  }

  Future<void> loadRoutes() async {
    loadingRoutes = true;
    routesError = null;
    notifyListeners();
    try {
      routes = await _api.getRoutes();
      if (routes.every((route) => route.id != selectedRouteId) &&
          routes.isNotEmpty) {
        selectedRouteId = routes.first.id;
      }
    } catch (error) {
      routesError = error.toString();
      routes = const [];
    } finally {
      loadingRoutes = false;
      notifyListeners();
    }
  }

  Future<void> selectRoute(String routeId) async {
    if (routeId == selectedRouteId) {
      return;
    }
    selectedRouteId = routeId;
    notifyListeners();
    await _persist();
    await loadTrips();
  }

  Future<void> selectDate(DateTime date) async {
    final day = IstClock.dateOnly(date);
    if (day == selectedDate) {
      return;
    }
    selectedDate = day;
    notifyListeners();
    await _persist();
    await loadTrips();
  }

  Future<void> loadTrips() async {
    final generation = ++_loadGeneration;
    final routeId = selectedRouteId;
    final date = selectedDate;
    loadingTrips = true;
    tripsError = null;
    notifyListeners();
    try {
      final result = await _api.getTrips(routeId: routeId, dateIst: date);
      if (generation != _loadGeneration) {
        return;
      }
      trips = result;
    } catch (error) {
      if (generation != _loadGeneration) {
        return;
      }
      trips = const [];
      tripsError = error.toString();
    } finally {
      if (generation == _loadGeneration) {
        loadingTrips = false;
        notifyListeners();
      }
    }
  }

  bool _isBookableDate(DateTime date) {
    final day = IstClock.dateOnly(date);
    return availableDates.contains(day);
  }

  Future<void> _persist() {
    return _prefs.saveSelection(
      routeId: selectedRouteId,
      dateYmd: IstClock.ymd(selectedDate),
    );
  }
}
