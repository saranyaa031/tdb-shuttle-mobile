import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/bookings/my_bookings_page.dart';
import '../../features/trips/booking_page.dart';
import '../../features/trips/trip_list_page.dart';
import '../storage/app_prefs.dart';
import '../time/ist_clock.dart';
import 'booking_link.dart';

GoRouter createAppRouter({
  required AppPrefs prefs,
  DateTime Function()? nowIst,
  String initialLocation = '/',
}) {
  final clock = nowIst ?? IstClock.now;

  String fallbackTripsLocation(Uri uri) {
    final route = uri.queryParameters['route'] ?? prefs.routeId ?? 'NLK-PMB';
    final date =
        uri.queryParameters['date'] ?? prefs.dateYmd ?? IstClock.ymd(clock());
    return '/trips?route=$route&date=$date';
  }

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/',
        redirect: (context, state) => fallbackTripsLocation(state.uri),
      ),
      GoRoute(
        path: '/trips',
        builder: (context, state) {
          final route = state.uri.queryParameters['route'];
          final date = state.uri.queryParameters['date'];
          return TripListPage(routeQuery: route, dateQuery: date);
        },
        routes: [
          GoRoute(
            path: ':tripId/book',
            builder: (context, state) {
              return BookingPage(tripId: state.pathParameters['tripId']!);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/bookings',
        builder: (context, state) {
          return MyBookingsPage(
            phoneQuery: state.uri.queryParameters['phone'],
            bookingIdQuery: state.uri.queryParameters['id'],
          );
        },
      ),
    ],
    redirect: (context, state) {
      final uri = state.uri;
      // tdbshuttle://trips?route=NLK-PMB&date=2026-12-27
      if (uri.host == 'trips' && (uri.path.isEmpty || uri.path == '/')) {
        final query = uri.query.isEmpty ? '' : '?${uri.query}';
        return '/trips$query';
      }
      // tdbshuttle://bookings?phone=9876543210&id=BKG-0001
      if (uri.host == 'bookings' && (uri.path.isEmpty || uri.path == '/')) {
        return bookingsLocation(
          phone: uri.queryParameters['phone'],
          bookingId: uri.queryParameters['id'],
        );
      }
      return null;
    },
    errorBuilder: (context, state) => Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 32,
                color: Theme.of(context).colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(state.error.toString(), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    ),
  );
}

String tripsLocation({required String routeId, required DateTime dateIst}) {
  return '/trips?route=$routeId&date=${IstClock.ymd(dateIst)}';
}
