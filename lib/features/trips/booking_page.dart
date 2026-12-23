import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/time/ist_clock.dart';
import '../../l10n/generated/app_localizations.dart';
import '../locale_controller.dart';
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
  final _resultFocus = FocusNode();
  final _idempotencyKey = const Uuid().v4();

  bool _submitting = false;
  String? _error;
  Booking? _booking;
  int? _remainingAfterBooking;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final search = context.read<TripSearchController>();
      if (search.trips.every((trip) => trip.id != widget.tripId)) {
        search.loadTrips();
      }
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _seatsController.dispose();
    _resultFocus.dispose();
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
    final l10n = AppLocalizations.of(context);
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
            ? l10n.tripDeparted
            : l10n.tripFull;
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
      final refreshed = _trip(context.read<TripSearchController>());
      final remaining = refreshed?.remainingSeats ?? 0;
      final message = l10n.bookingSuccess(booking.seats, remaining);
      setState(() {
        _booking = booking;
        _remainingAfterBooking = remaining;
        _submitting = false;
      });
      await SemanticsService.sendAnnouncement(
        View.of(context),
        message,
        Directionality.of(context),
      );
      _resultFocus.requestFocus();
    } catch (_) {
      if (!mounted) {
        return;
      }
      setState(() {
        _submitting = false;
        _error = l10n.bookingFailed;
      });
      await SemanticsService.sendAnnouncement(
        View.of(context),
        l10n.bookingFailed,
        Directionality.of(context),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final locale = context.watch<LocaleController>().locale.languageCode;
    final search = context.watch<TripSearchController>();
    final trip = _trip(search);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.bookTrip)),
      body: SafeArea(
        child: trip == null
            ? Center(
                child: search.loadingTrips
                    ? const CircularProgressIndicator()
                    : Text(l10n.noTrips),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: _booking != null
                    ? _SuccessView(
                        booking: _booking!,
                        remaining: _remainingAfterBooking ?? 0,
                        focusNode: _resultFocus,
                        locale: locale,
                      )
                    : Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              l10n.departureTime(
                                IstClock.formatTime(trip.departureIst, locale),
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(l10n.remainingSeats(trip.remainingSeats)),
                            const SizedBox(height: 16),
                            TextFormField(
                              key: const Key('nameField'),
                              controller: _nameController,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.passengerName,
                                border: const OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().length < 2) {
                                  return l10n.nameRequired;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              key: const Key('phoneField'),
                              controller: _phoneController,
                              keyboardType: TextInputType.phone,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: l10n.phoneNumber,
                                border: const OutlineInputBorder(),
                              ),
                              validator: (value) {
                                if (value == null ||
                                    !isValidIndianMobile(value)) {
                                  return l10n.phoneInvalid;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              key: const Key('seatsField'),
                              controller: _seatsController,
                              keyboardType: TextInputType.number,
                              decoration: InputDecoration(
                                labelText: l10n.seats,
                                border: const OutlineInputBorder(),
                              ),
                              validator: (value) {
                                final seats = int.tryParse(value?.trim() ?? '');
                                if (seats == null || seats < 1) {
                                  return l10n.seatsInvalid;
                                }
                                if (seats > trip.remainingSeats) {
                                  return l10n.seatsExceed(trip.remainingSeats);
                                }
                                return null;
                              },
                            ),
                            if (_error != null) ...[
                              const SizedBox(height: 12),
                              Text(
                                _error!,
                                key: const Key('bookingError'),
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                              ),
                            ],
                            const SizedBox(height: 20),
                            Semantics(
                              button: true,
                              label: l10n.semanticsBook,
                              child: FilledButton(
                                key: const Key('submitBooking'),
                                onPressed: _submitting
                                    ? null
                                    : () => _submit(trip),
                                style: FilledButton.styleFrom(
                                  minimumSize: const Size.fromHeight(48),
                                ),
                                child: Text(
                                  _submitting
                                      ? l10n.bookingInProgress
                                      : l10n.submitBooking,
                                ),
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

class _SuccessView extends StatelessWidget {
  const _SuccessView({
    required this.booking,
    required this.remaining,
    required this.focusNode,
    required this.locale,
  });

  final Booking booking;
  final int remaining;
  final FocusNode focusNode;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Focus(
            focusNode: focusNode,
            child: Text(
              l10n.bookingSuccess(booking.seats, remaining),
              key: const Key('bookingSuccess'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(l10n.bookingIdLabel(booking.id)),
        const SizedBox(height: 8),
        Text(
          l10n.departureTime(
            IstClock.formatTime(booking.departureIst, locale),
          ),
        ),
        const SizedBox(height: 20),
        FilledButton(
          key: const Key('backToTrips'),
          onPressed: () => context.pop(),
          style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(48)),
          child: Text(l10n.backToTrips),
        ),
      ],
    );
  }
}
