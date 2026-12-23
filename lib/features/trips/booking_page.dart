import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../api/models.dart';
import '../../api/shuttle_api.dart';
import '../../core/motion/app_motion.dart';
import '../../core/routing/booking_link.dart';
import '../../core/theme/app_tokens.dart';
import '../../core/time/ist_clock.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/brand_app_bar.dart';
import '../../l10n/generated/app_localizations.dart';
import '../bookings/booking_share.dart';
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
      appBar: BrandAppBar(title: l10n.bookTrip, subtitle: l10n.appTitle),
      body: SafeArea(
        child: _booking != null
            ? SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: _SuccessView(
                  booking: _booking!,
                  remaining: _remainingAfterBooking ?? 0,
                  focusNode: _resultFocus,
                  locale: locale,
                ),
              )
            : trip == null
            ? Center(
                child: search.loadingTrips
                    ? const Padding(
                        padding: EdgeInsets.all(AppSpacing.md),
                        child: AppSkeletonList(itemCount: 2),
                      )
                    : AppEmptyState(
                        icon: Icons.directions_bus_outlined,
                        message: l10n.noTrips,
                      ),
              )
            : SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AppSurface(
                        padding: const EdgeInsets.all(AppSpacing.md),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Theme.of(
                                  context,
                                ).colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(
                                  AppRadii.md,
                                ),
                              ),
                              child: Icon(
                                Icons.schedule,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.departureTime(
                                      IstClock.formatTime(
                                        trip.departureIst,
                                        locale,
                                      ),
                                    ),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: AppSpacing.xs),
                                  Text(
                                    l10n.remainingSeats(trip.remainingSeats),
                                    style: Theme.of(
                                      context,
                                    ).textTheme.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('nameField'),
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.passengerName,
                          prefixIcon: const Icon(
                            Icons.person_outline,
                            size: AppIconSize.lg,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().length < 2) {
                            return l10n.nameRequired;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('phoneField'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: l10n.phoneNumber,
                          prefixIcon: const Icon(
                            Icons.phone_outlined,
                            size: AppIconSize.lg,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || !isValidIndianMobile(value)) {
                            return l10n.phoneInvalid;
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      TextFormField(
                        key: const Key('seatsField'),
                        controller: _seatsController,
                        keyboardType: TextInputType.number,
                        decoration: InputDecoration(
                          labelText: l10n.seats,
                          prefixIcon: const Icon(
                            Icons.event_seat_outlined,
                            size: AppIconSize.lg,
                          ),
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
                        const SizedBox(height: AppSpacing.md),
                        AppSurface(
                          padding: const EdgeInsets.all(AppSpacing.md),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.error_outline,
                                size: AppIconSize.md,
                                color: Theme.of(context).colorScheme.error,
                              ),
                              const SizedBox(width: AppSpacing.sm),
                              Expanded(
                                child: Text(
                                  _error!,
                                  key: const Key('bookingError'),
                                  style: TextStyle(
                                    color: Theme.of(context).colorScheme.error,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Semantics(
                        button: true,
                        label: l10n.semanticsBook,
                        child: FilledButton.icon(
                          key: const Key('submitBooking'),
                          onPressed: _submitting ? null : () => _submit(trip),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          icon: Icon(
                            _submitting
                                ? Icons.hourglass_top
                                : Icons.confirmation_number_outlined,
                            size: AppIconSize.md,
                          ),
                          label: Text(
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
    final scheme = Theme.of(context).colorScheme;
    return AppSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ScaleIn(
            child: Icon(Icons.check_circle, size: 48, color: scheme.tertiary),
          ),
          const SizedBox(height: AppSpacing.md),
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
          const SizedBox(height: AppSpacing.sm),
          Text(l10n.bookingIdLabel(booking.id)),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.departureTime(
              IstClock.formatTime(booking.departureIst, locale),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          BookingShareActions(
            booking: booking,
            shareMessage: l10n.shareBookingMessage(
              booking.id,
              booking.phone,
              bookingDeepLink(phone: booking.phone, bookingId: booking.id),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          FilledButton(
            key: const Key('backToTrips'),
            onPressed: () => context.pop(),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(48),
            ),
            child: Text(l10n.backToTrips),
          ),
        ],
      ),
    );
  }
}
