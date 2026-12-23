import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/motion/app_motion.dart';
import '../../core/routing/app_router.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/time/ist_clock.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/brand_app_bar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../locale_controller.dart';
import '../theme_controller.dart';
import 'trip_search_controller.dart';

class TripListPage extends StatefulWidget {
  const TripListPage({super.key, this.routeQuery, this.dateQuery});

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
    final themeController = context.watch<ThemeController>();
    final controller = context.watch<TripSearchController>();
    return Scaffold(
      appBar: BrandAppBar(
        title: l10n.appTitle,
        subtitle: l10n.brandSubtitle,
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
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.lg),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  Semantics(
                    button: true,
                    label: l10n.semanticsLanguage,
                    child: OutlinedButton(
                      key: const Key('languageToggle'),
                      onPressed: () =>
                          context.read<LocaleController>().toggle(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      child: Text(
                        locale.languageCode == 'ml'
                            ? l10n.languageEnglish
                            : l10n.languageMalayalam,
                      ),
                    ),
                  ),
                  Semantics(
                    button: true,
                    label: themeController.isDark
                        ? l10n.semanticsThemeToLight
                        : l10n.semanticsThemeToDark,
                    child: OutlinedButton.icon(
                      key: const Key('themeToggle'),
                      onPressed: () => context.read<ThemeController>().toggle(),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(48, 48),
                      ),
                      icon: Icon(
                        themeController.isDark
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                        size: AppIconSize.md,
                      ),
                      label: Text(
                        themeController.isDark
                            ? l10n.themeLight
                            : l10n.themeDark,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
              child: AppNoteBanner(text: l10n.istNote),
            ),
            if (controller.loadingRoutes)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: LinearProgressIndicator(),
              )
            else if (controller.routesError != null)
              AppErrorState(
                message: l10n.routesError,
                retryLabel: l10n.retry,
                retrySemantics: l10n.semanticsRetry,
                onRetry: controller.loadRoutes,
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: AppSurface(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.sm,
                    AppSpacing.xs,
                    AppSpacing.sm,
                    AppSpacing.xs,
                  ),
                  child: Semantics(
                    label: l10n.semanticsRoute,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: l10n.selectRoute,
                        prefixIcon: const Icon(
                          Icons.alt_route,
                          size: AppIconSize.lg,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          key: const Key('routeDropdown'),
                          isExpanded: true,
                          value:
                              controller.routes.any(
                                (route) =>
                                    route.id == controller.selectedRouteId,
                              )
                              ? controller.selectedRouteId
                              : null,
                          items: [
                            for (final route in controller.routes)
                              DropdownMenuItem(
                                value: route.id,
                                child: Text(route.nameFor(locale.languageCode)),
                              ),
                          ],
                          onChanged: _onRouteChanged,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: AppSpacing.md),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: Text(
                l10n.selectDate,
                style: Theme.of(context).textTheme.titleSmall,
              ),
            ),
            SizedBox(
              height: 72,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.sm,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: controller.availableDates.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (context, index) {
                  final date = controller.availableDates[index];
                  final selected = date == controller.selectedDate;
                  final label = IstClock.formatDate(date, locale.languageCode);
                  return Semantics(
                    button: true,
                    selected: selected,
                    label: l10n.semanticsDate(label),
                    child: ChoiceChip(
                      key: Key('date-${IstClock.ymd(date)}'),
                      avatar: Icon(
                        selected
                            ? Icons.event_available
                            : Icons.calendar_today_outlined,
                        size: AppIconSize.sm,
                      ),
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
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.md,
                AppSpacing.sm,
                AppSpacing.md,
                AppSpacing.sm,
              ),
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
      return const AppSkeletonList();
    }
    if (controller.tripsError != null) {
      return AppErrorState(
        message: l10n.loadError,
        retryLabel: l10n.retry,
        retrySemantics: l10n.semanticsRetry,
        onRetry: controller.loadTrips,
      );
    }
    if (controller.trips.isEmpty) {
      return AppEmptyState(
        icon: Icons.directions_bus_outlined,
        message: l10n.noTrips,
        messageKey: const Key('emptyTrips'),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.md,
        0,
        AppSpacing.md,
        AppSpacing.md,
      ),
      child: Column(
        children: [
          for (var index = 0; index < controller.trips.length; index++)
            Builder(
              builder: (context) {
                final trip = controller.trips[index];
                final time = IstClock.formatTime(trip.departureIst, locale);
                final departed = trip.isDeparted(controller.nowIst);
                final bookable = trip.canBook(controller.nowIst);
                final status = departed
                    ? l10n.departed
                    : trip.isFull
                    ? l10n.full
                    : l10n.remainingSeats(trip.remainingSeats);

                return FadeSlideIn(
                  delay: Duration(milliseconds: 40 * index),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppSurface(
                      child: Semantics(
                        button: bookable,
                        enabled: bookable,
                        label: l10n.semanticsTrip(time, trip.remainingSeats),
                        child: ListTile(
                          key: Key('trip-${trip.id}'),
                          minVerticalPadding: 12,
                          leading: Icon(
                            departed
                                ? Icons.directions_bus_outlined
                                : Icons.directions_bus_filled,
                            size: AppIconSize.lg,
                          ),
                          title: Text(
                            l10n.departureTime(time),
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(status, key: Key('remaining-${trip.id}')),
                              if (!departed)
                                SeatMeter(
                                  remaining: trip.remainingSeats,
                                  capacity: trip.capacity,
                                ),
                            ],
                          ),
                          trailing: bookable
                              ? const Icon(
                                  Icons.chevron_right,
                                  size: AppIconSize.lg,
                                )
                              : null,
                          enabled: bookable,
                          onTap: bookable
                              ? () => context.push(
                                  '/trips/${trip.id}/book?route=${controller.selectedRouteId}&date=${IstClock.ymd(controller.selectedDate)}',
                                )
                              : null,
                        ),
                      ),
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
