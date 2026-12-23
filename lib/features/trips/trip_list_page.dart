import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/time/ist_clock.dart';
import 'trip_search_controller.dart';

class TripListPage extends StatefulWidget {
  const TripListPage({
    super.key,
    this.routeQuery,
    this.dateQuery,
  });

  final String? routeQuery;
  final String? dateQuery;

  @override
  State<TripListPage> createState() => _TripListPageState();
}

class _TripListPageState extends State<TripListPage> {
  bool _synced = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromRoute());
  }

  @override
  void didUpdateWidget(covariant TripListPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.routeQuery != widget.routeQuery ||
        oldWidget.dateQuery != widget.dateQuery) {
      _syncFromRoute();
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    WidgetsBinding.instance.addPostFrameCallback((_) => _syncFromRoute());
  }

  void _syncFromRoute() {
    if (!mounted) {
      return;
    }
    final controller = context.read<TripSearchController>();
    final queryDate = IstClock.parseYmd(widget.dateQuery);
    final routeMismatch =
        widget.routeQuery != null &&
        widget.routeQuery != controller.selectedRouteId;
    final dateMismatch =
        queryDate != null && queryDate != controller.selectedDate;
    if (!_synced || routeMismatch || dateMismatch) {
      _synced = true;
      controller.bootstrap(
        routeQuery: widget.routeQuery,
        dateQuery: widget.dateQuery,
      );
    }
  }

  Future<void> _onRouteChanged(String? routeId) async {
    if (routeId == null) {
      return;
    }
    final controller = context.read<TripSearchController>();
    await controller.selectRoute(routeId);
    if (!mounted) {
      return;
    }
    context.push(
      tripsLocation(
        routeId: controller.selectedRouteId,
        dateIst: controller.selectedDate,
      ),
    );
  }

  Future<void> _onDateChanged(DateTime date) async {
    final controller = context.read<TripSearchController>();
    await controller.selectDate(date);
    if (!mounted) {
      return;
    }
    context.push(
      tripsLocation(
        routeId: controller.selectedRouteId,
        dateIst: controller.selectedDate,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<TripSearchController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('TDB Shuttle'),
        actions: [
          IconButton(
            key: const Key('openBookings'),
            tooltip: 'My bookings',
            onPressed: () => context.push('/bookings'),
            icon: const Icon(Icons.confirmation_number_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text('All times are shown in India Standard Time (IST).'),
            ),
            if (controller.loadingRoutes)
              const LinearProgressIndicator()
            else if (controller.routesError != null)
              _ErrorBanner(
                message: 'Could not load routes. Check the connection and retry.',
                onRetry: controller.loadRoutes,
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Route',
                    border: OutlineInputBorder(),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      key: const Key('routeDropdown'),
                      isExpanded: true,
                      value: controller.routes.any(
                        (route) => route.id == controller.selectedRouteId,
                      )
                          ? controller.selectedRouteId
                          : null,
                      items: [
                        for (final route in controller.routes)
                          DropdownMenuItem(
                            value: route.id,
                            child: Text(route.nameEn),
                          ),
                      ],
                      onChanged: _onRouteChanged,
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Travel date'),
            ),
            SizedBox(
              height: 64,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: controller.availableDates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final date = controller.availableDates[index];
                  return ChoiceChip(
                    key: Key('date-${IstClock.ymd(date)}'),
                    label: Text(IstClock.formatDate(date, 'en')),
                    selected: date == controller.selectedDate,
                    onSelected: (_) => _onDateChanged(date),
                  );
                },
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text('Trips'),
            ),
            _TripListBody(controller: controller),
          ],
        ),
      ),
    );
  }
}

class _TripListBody extends StatelessWidget {
  const _TripListBody({required this.controller});

  final TripSearchController controller;

  @override
  Widget build(BuildContext context) {
    if (controller.loadingTrips) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: CircularProgressIndicator(key: Key('tripsLoading')),
        ),
      );
    }
    if (controller.tripsError != null) {
      return _ErrorBanner(
        message: 'Could not load trips. Check the connection and retry.',
        onRetry: controller.loadTrips,
      );
    }
    if (controller.trips.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(24),
        child: Center(
          child: Text(
            'No trips for this route and date.',
            key: Key('emptyTrips'),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          for (final trip in controller.trips)
            Builder(
              builder: (context) {
                final departed = trip.isDeparted(controller.nowIst);
                final bookable = trip.canBook(controller.nowIst);
                final status = departed
                    ? 'Departed'
                    : trip.isFull
                    ? 'Full'
                    : '${trip.remainingSeats} seats left';
                return Card(
                  child: ListTile(
                    key: Key('trip-${trip.id}'),
                    title: Text(
                      'Departs ${IstClock.formatTime(trip.departureIst, 'en')} IST',
                    ),
                    subtitle: Text(status, key: Key('remaining-${trip.id}')),
                    trailing: bookable
                        ? const Icon(Icons.chevron_right)
                        : Text(status),
                    enabled: bookable,
                    onTap: bookable
                        ? () => context.push(
                            '/trips/${trip.id}/book?route=${controller.selectedRouteId}&date=${IstClock.ymd(controller.selectedDate)}',
                          )
                        : null,
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message, required this.onRetry});

  final String message;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(message, key: const Key('errorMessage'), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('retryButton'),
            onPressed: onRetry,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }
}
