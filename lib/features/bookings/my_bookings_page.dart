import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../api/models.dart';
import '../../core/time/ist_clock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../locale_controller.dart';
import '../trips/trip_search_controller.dart';
import 'my_bookings_controller.dart';

class MyBookingsPage extends StatefulWidget {
  const MyBookingsPage({super.key});

  @override
  State<MyBookingsPage> createState() => _MyBookingsPageState();
}

class _MyBookingsPageState extends State<MyBookingsPage> {
  final _phoneController = TextEditingController();

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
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
      appBar: AppBar(title: Text(l10n.myBookings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Text(l10n.istNote),
            const SizedBox(height: 12),
            TextField(
              key: const Key('lookupPhoneField'),
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: l10n.lookupPhone,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Semantics(
              button: true,
              label: l10n.semanticsSearch,
              child: FilledButton(
                key: const Key('searchBookings'),
                onPressed: controller.loading
                    ? null
                    : () => context.read<MyBookingsController>().search(
                        _phoneController.text,
                      ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(l10n.searchBookings),
              ),
            ),
            const SizedBox(height: 16),
            if (controller.loading)
              const Center(child: CircularProgressIndicator())
            else if (controller.error != null)
              Text(l10n.bookingsError, key: const Key('bookingsError'))
            else if (controller.searched && controller.bookings.isEmpty)
              Text(l10n.noBookings, key: const Key('noBookings'))
            else
              for (final booking in controller.bookings)
                _BookingCard(
                  booking: booking,
                  summary: l10n.bookingSummary(
                    _routeName(booking.routeId, locale),
                    IstClock.formatDate(booking.dateIst, locale),
                    IstClock.formatTime(booking.departureIst, locale),
                    booking.seats,
                    booking.status == BookingStatus.cancelled
                        ? l10n.statusCancelled
                        : l10n.statusConfirmed,
                  ),
                  departed: booking.isDeparted(controller.nowIst),
                  onCancel: () => _confirmCancel(booking),
                ),
            if (controller.cancelError != null &&
                controller.cancelError != 'departed')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.cancelFailed,
                  key: const Key('cancelError'),
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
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
    required this.departed,
    required this.onCancel,
  });

  final Booking booking;
  final String summary;
  final bool departed;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final canCancel =
        booking.status == BookingStatus.confirmed && !departed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(summary, key: Key('booking-${booking.id}')),
            if (departed && booking.status == BookingStatus.confirmed)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  l10n.cancelDeparted,
                  key: Key('departed-${booking.id}'),
                ),
              ),
            if (booking.status == BookingStatus.confirmed)
              Align(
                alignment: Alignment.centerLeft,
                child: Semantics(
                  button: true,
                  enabled: canCancel,
                  label: l10n.semanticsCancel(booking.id),
                  child: TextButton(
                    key: Key('cancel-${booking.id}'),
                    onPressed: canCancel ? onCancel : null,
                    style: TextButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: Text(l10n.cancelBooking),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
