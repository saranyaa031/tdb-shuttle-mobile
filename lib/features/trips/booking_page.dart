import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/time/ist_clock.dart';
import 'trip_search_controller.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key, required this.tripId});

  final String tripId;

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _seatsController = TextEditingController(text: '1');
  final _idempotencyKey = const Uuid().v4();

  bool _submitting = false;
  String? _error;
  Booking? _booking;
  int? _remainingAfterBooking;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _seatsController.dispose();
    super.dispose();
  }

  Trip? _trip(TripSearchController controller) {
    for (final trip in controller.trips) {
      if (trip.id == widget.tripId) {
        return trip;
      }
    }
    return null;
  }

  Future<void> _submit(Trip trip) async {
    if (_submitting) {
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    setState(() {
      _submitting = true;
      _error = null;
    });
    final search = context.read<TripSearchController>();
    await search.loadTrips();
    if (!mounted) {
      return;
    }
    final latest = _trip(search) ?? trip;
    if (!latest.canBook(search.nowIst)) {
      setState(() {
        _submitting = false;
        _error = latest.isDeparted(search.nowIst)
            ? 'This trip has already departed.'
            : 'This trip is full.';
      });
      return;
    }
    try {
      final booking = await context.read<ShuttleApi>().createBooking(
        CreateBookingRequest(
          tripId: latest.id,
          passengerName: _nameController.text,
          phone: _phoneController.text,
          seats: int.parse(_seatsController.text.trim()),
          idempotencyKey: _idempotencyKey,
        ),
      );
      if (!mounted) {
        return;
      }
      await context.read<TripSearchController>().loadTrips();
      if (!mounted) {
        return;
      }
      setState(() {
        _booking = booking;
        _remainingAfterBooking =
            _trip(context.read<TripSearchController>())?.remainingSeats ?? 0;
        _error = null;
        _submitting = false;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = 'Booking failed. Your details were kept so you can retry.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final search = context.watch<TripSearchController>();
    final trip = _trip(search);

    return Scaffold(
      appBar: AppBar(title: const Text('Book trip')),
      body: SafeArea(
        child: trip == null
            ? const Center(child: Text('No trips for this route and date.'))
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _booking != null
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            'Booking confirmed for ${_booking!.seats} seat(s). Remaining seats: $_remainingAfterBooking.',
                            key: const Key('bookingSuccess'),
                          ),
                          const SizedBox(height: 8),
                          Text('Booking ID: ${_booking!.id}'),
                          const SizedBox(height: 20),
                          FilledButton(
                            key: const Key('backToTrips'),
                            onPressed: () => context.pop(),
                            child: const Text('Back to trips'),
                          ),
                        ],
                      )
                    : Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Departs ${IstClock.formatTime(trip.departureIst, 'en')} IST',
                            ),
                            Text('${trip.remainingSeats} seats left'),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const Key('nameField'),
                              controller: _nameController,
                              decoration: const InputDecoration(
                                labelText: 'Passenger name',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().length < 2) {
                                  return 'Enter the passenger name.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              key: const Key('phoneField'),
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Phone number',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    !isValidIndianMobile(value)) {
                                  return 'Enter a 10-digit Indian mobile number.';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              key: const Key('seatsField'),
                              controller: _seatsController,
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'Seats',
                                border: OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final seats = int.tryParse(value?.trim() ?? '');
                                if (seats == null || seats < 1) {
                                  return 'Enter at least 1 seat.';
                                }
                                if (seats > trip.remainingSeats) {
                                  return 'Only ${trip.remainingSeats} seats are left.';
                                }
                                return null;
                              },
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                key: const Key('bookingError'),
                              ),
                            ],
                            const SizedBox(height: 20),
                            FilledButton(
                              key: const Key('submitBooking'),
                              onPressed: _submitting ? null : () => _submit(trip),
                              child: Text(
                                _submitting ? 'Booking seats' : 'Book seats',
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
      ),
    );
  }
}
