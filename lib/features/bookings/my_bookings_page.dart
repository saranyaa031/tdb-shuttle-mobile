import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../api/models.dart';
import '../../core/motion/app_motion.dart';
import '../../core/routing/booking_link.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/time/ist_clock.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/brand_app_bar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../locale_controller.dart';
import '../trips/trip_search_controller.dart';
import 'booking_share.dart';
import 'my_bookings_controller.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key, this.phoneQuery, this.bookingIdQuery});

  final String? phoneQuery;
  final String? bookingIdQuery;

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final _phoneController = TextEditingController();
  String? _appliedPhoneQuery;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _openFromQuery());
  }

  @override
  void didUpdateWidget(covariant MyBookingsPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.phoneQuery != widget.phoneQuery ||
        oldWidget.bookingIdQuery != widget.bookingIdQuery) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _openFromQuery());
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _openFromQuery() async {
    if (!mounted) {
      return;
    }
    final search = context.read<TripSearchController>();
    if (search.routes.isEmpty) {
      await search.loadRoutes();
    }
    if (!mounted) {
      return;
    }
    final phone = widget.phoneQuery;
    if (phone == null || phone.isEmpty || phone == _appliedPhoneQuery) {
      return;
    }
    _appliedPhoneQuery = phone;
    _phoneController.text = phone;
    await context.read<MyBookingsController>().search(phone);
  }

  String _routeName(String routeId, String languageCode) {
    final routes = context.read<TripSearchController>().routes;
    for (final route in routes) {
      if (route.id == routeId) {
        return route.nameFor(languageCode);
      }
    }
    return routeId;
  }

  Future<void> _confirmCancel(Booking booking) async {
    final l10n = AppLocalizations.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(l10n.confirmCancelTitle),
          content: Text(l10n.confirmCancelBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(l10n.confirmCancelNo),
            ),
            FilledButton(
              key: const Key('confirmCancel'),
              onPressed: () => Navigator.of(context).pop(true),
              style: FilledButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(l10n.confirmCancelYes),
            ),
          ],
        );
      },
    );
    if (confirmed == true && mounted) {
      await context.read<MyBookingsController>().cancel(booking.id);
      if (mounted) {
        await context.read<TripSearchController>().loadTrips();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = context.watch<LocaleController>().locale.languageCode;
    final controller = context.watch<MyBookingsController>();

    return Scaffold(
      appBar: BrandAppBar(title: l10n.myBookings, subtitle: l10n.appTitle),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            AppNoteBanner(text: l10n.istNote),
            const SizedBox(height: AppSpacing.md),
            AppSurface(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    key: const Key('lookupPhoneField'),
                    controller: _phoneController,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(
                      labelText: l10n.lookupPhone,
                      errorText: controller.validationError == null
                          ? null
                          : l10n.phoneInvalid,
                      prefixIcon: const Icon(
                        Icons.phone_outlined,
                        size: AppIconSize.lg,
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    button: true,
                    label: l10n.semanticsSearch,
                    child: FilledButton.icon(
                      key: const Key('searchBookings'),
                      onPressed: controller.loading
                          ? null
                          : () => context.read<MyBookingsController>().search(
                              _phoneController.text,
                            ),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      icon: const Icon(Icons.search, size: AppIconSize.md),
                      label: Text(l10n.searchBookings),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            if (controller.loading)
              const AppSkeletonList(itemCount: 2)
            else if (controller.error != null)
              AppErrorState(
                message: l10n.bookingsError,
                messageKey: const Key('bookingsError'),
                retryLabel: l10n.retry,
                retrySemantics: l10n.semanticsRetry,
                onRetry: () => context.read<MyBookingsController>().search(
                  _phoneController.text,
                ),
              )
            else if (controller.validationError != null)
              const SizedBox.shrink()
            else if (controller.searched && controller.bookings.isEmpty)
              AppEmptyState(
                icon: Icons.confirmation_number_outlined,
                message: l10n.noBookings,
                messageKey: const Key('noBookings'),
              )
            else
              for (var index = 0; index < controller.bookings.length; index++)
                FadeSlideIn(
                  delay: Duration(milliseconds: 40 * index),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: _BookingCard(
                      booking: controller.bookings[index],
                      highlighted:
                          widget.bookingIdQuery ==
                          controller.bookings[index].id,
                      summary: l10n.bookingSummary(
                        _routeName(controller.bookings[index].routeId, locale),
                        IstClock.formatDate(
                          controller.bookings[index].dateIst,
                          locale,
                        ),
                        IstClock.formatTime(
                          controller.bookings[index].departureIst,
                          locale,
                        ),
                        controller.bookings[index].seats,
                        controller.bookings[index].status ==
                                BookingStatus.cancelled
                            ? l10n.statusCancelled
                            : l10n.statusConfirmed,
                      ),
                      shareMessage: l10n.shareBookingMessage(
                        controller.bookings[index].id,
                        controller.bookings[index].phone,
                        bookingDeepLink(
                          phone: controller.bookings[index].phone,
                          bookingId: controller.bookings[index].id,
                        ),
                      ),
                      departed: controller.bookings[index].isDeparted(
                        controller.nowIst,
                      ),
                      onCancel: () =>
                          _confirmCancel(controller.bookings[index]),
                    ),
                  ),
                ),
            if (controller.cancelError != null &&
                controller.cancelError != 'departed')
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: AppSurface(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline,
                        size: AppIconSize.md,
                        color: Theme.of(context).colorScheme.error,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          l10n.cancelFailed,
                          key: const Key('cancelError'),
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BookingCard extends StatelessWidget {
  const _BookingCard({
    required this.booking,
    required this.summary,
    required this.shareMessage,
    required this.departed,
    required this.onCancel,
    this.highlighted = false,
  });

  final Booking booking;
  final String summary;
  final String shareMessage;
  final bool departed;
  final VoidCallback onCancel;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canCancel = booking.status == BookingStatus.confirmed && !departed;
    final cancelled = booking.status == BookingStatus.cancelled;

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.lg),
        border: highlighted
            ? Border.all(color: Theme.of(context).colorScheme.primary, width: 2)
            : null,
      ),
      child: AppSurface(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(
                  cancelled
                      ? Icons.confirmation_number_outlined
                      : Icons.confirmation_number,
                  size: AppIconSize.lg,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    summary,
                    key: Key('booking-${booking.id}'),
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              ],
            ),
            if (departed && booking.status == BookingStatus.confirmed)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  l10n.cancelDeparted,
                  key: Key('departed-${booking.id}'),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            const SizedBox(height: AppSpacing.sm),
            BookingShareActions(booking: booking, shareMessage: shareMessage),
            if (booking.status == BookingStatus.confirmed)
              Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  enabled: canCancel,
                  label: l10n.semanticsCancel(booking.id),
                  child: TextButton.icon(
                    key: Key('cancel-${booking.id}'),
                    onPressed: canCancel ? onCancel : null,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    icon: const Icon(
                      Icons.cancel_outlined,
                      size: AppIconSize.md,
                    ),
                    label: Text(l10n.cancelBooking),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
