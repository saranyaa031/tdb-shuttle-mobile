import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/routing/app_router.dart';
import '../../core/time/ist_clock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../locale_controller.dart';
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
    final l10n = AppLocalizations.of(context);
    final locale = context.watch<LocaleController>().locale;
    final controller = context.watch<TripSearchController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appTitle),
        actions: [
          Semantics(
            button: true,
            label: l10n.semanticsMyBookings,
            child: IconButton(
              key: const Key('openBookings'),
              tooltip: l10n.myBookings,
              onPressed: () => context.push('/bookings'),
              icon: const Icon(Icons.confirmation_number_outlined),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
            ),
          ),
          Semantics(
            button: true,
            label: l10n.semanticsLanguage,
            child: TextButton(
              key: const Key('languageToggle'),
              onPressed: () => context.read<LocaleController>().toggle(),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
              ),
              child: Text(
                locale.languageCode == 'ml'
                    ? l10n.languageEnglish
                    : l10n.languageMalayalam,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Text(
                l10n.istNote,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            if (controller.loadingRoutes)
              const LinearProgressIndicator()
            else if (controller.routesError != null)
              _ErrorBanner(
                message: l10n.routesError,
                onRetry: controller.loadRoutes,
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Semantics(
                  label: l10n.semanticsRoute,
                  child: InputDecorator(
                    decoration: InputDecoration(
                      labelText: l10n.selectRoute,
                      border: const OutlineInputBorder(),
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
                              child: Text(
                                route.nameFor(locale.languageCode),
                              ),
                            ),
                        ],
                        onChanged: _onRouteChanged,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                l10n.selectDate,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            SizedBox(
              height: 72,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                scrollDirection: Axis.horizontal,
                itemCount: controller.availableDates.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final date = controller.availableDates[index];
                  final selected = date == controller.selectedDate;
                  final label = IstClock.formatDate(
                    date,
                    locale.languageCode,
                  );
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: l10n.semanticsDate(label),
                    child: ChoiceChip(
                      key: Key('date-${IstClock.ymd(date)}'),
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) => _onDateChanged(date),
                      materialTapTargetSize: MaterialTapTargetSize.padded,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
              child: Text(
                l10n.tripsTitle,
                style: Theme.of(context).textTheme.titleMedium,
              ),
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
    final l10n = AppLocalizations.of(context);
    final locale = context.watch<LocaleController>().locale.languageCode;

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
        message: l10n.loadError,
        onRetry: controller.loadTrips,
      );
    }
    if (controller.trips.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Center(child: Text(l10n.noTrips, key: const Key('emptyTrips'))),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
      child: Column(
        children: [
          for (final trip in controller.trips)
            Builder(
              builder: (context) {
                final time = IstClock.formatTime(trip.departureIst, locale);
                final departed = trip.isDeparted(controller.nowIst);
                final bookable = trip.canBook(controller.nowIst);
                final status = departed
                    ? l10n.departed
                    : trip.isFull
                    ? l10n.full
                    : l10n.remainingSeats(trip.remainingSeats);

                return Card(
                  child: Semantics(
                    button: bookable,
                    enabled: bookable,
                    label: l10n.semanticsTrip(time, trip.remainingSeats),
                    child: ListTile(
                      key: Key('trip-${trip.id}'),
                      minVerticalPadding: 12,
                      title: Text(l10n.departureTime(time)),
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
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(message, key: const Key('errorMessage'), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          Semantics(
            button: true,
            label: l10n.semanticsRetry,
            child: FilledButton(
              key: const Key('retryButton'),
              onPressed: onRetry,
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(l10n.retry),
            ),
          ),
        ],
      ),
    );
  }
}
