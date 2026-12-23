import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../api/models.dart';
import '../../core/time/ist_clock.dart';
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

  String _routeName(String routeId) {
    final routes = context.read<TripSearchController>().routes;
    for (final route in routes) {
      if (route.id == routeId) {
        return route.nameEn;
      }
    }
    return routeId;
  }

  Future<void> _confirmCancel(Booking booking) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Cancel this booking?'),
          content: const Text('Seats will be released if cancellation succeeds.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Keep booking'),
            ),
            FilledButton(
              key: const Key('confirmCancel'),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Cancel booking'),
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
    final controller = context.watch<MyBookingsController>();

    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('All times are shown in India Standard Time (IST).'),
            const SizedBox(height: 12),
            TextField(
              key: const Key('lookupPhoneField'),
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Phone number used for booking',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            FilledButton(
              key: const Key('searchBookings'),
              onPressed: controller.loading
                  ? null
                  : () => context.read<MyBookingsController>().search(
                      _phoneController.text,
                    ),
              child: const Text('Search bookings'),
            ),
            const SizedBox(height: 16),
            if (controller.loading)
              const Center(child: CircularProgressIndicator())
            else if (controller.error != null)
              const Text(
                'Could not load bookings. Retry.',
                key: Key('bookingsError'),
              )
            else if (controller.searched && controller.bookings.isEmpty)
              const Text(
                'No bookings found for this phone number.',
                key: Key('noBookings'),
              )
            else
              for (final booking in controller.bookings)
                _BookingCard(
                  booking: booking,
                  summary:
                      '${_routeName(booking.routeId)} · ${IstClock.formatDate(booking.dateIst, 'en')} · ${IstClock.formatTime(booking.departureIst, 'en')} IST · ${booking.seats} seat(s) · ${booking.status == BookingStatus.cancelled ? 'Cancelled' : 'Confirmed'}',
                  departed: booking.isDeparted(controller.nowIst),
                  onCancel: () => _confirmCancel(booking),
                ),
            if (controller.cancelError != null &&
                controller.cancelError != 'departed')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Cancellation failed. The booking was restored.',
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
                  'This trip has already departed. Cancellation is closed.',
                  key: Key('departed-${booking.id}'),
                ),
              ),
            if (booking.status == BookingStatus.confirmed)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton(
                  key: Key('cancel-${booking.id}'),
                  onPressed: canCancel ? onCancel : null,
                  child: const Text('Cancel booking'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
