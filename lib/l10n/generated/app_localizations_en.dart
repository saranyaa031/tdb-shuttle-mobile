// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'TDB Shuttle';

  @override
  String get brandSubtitle => 'Nilakkal · Pamba · Erumeli';

  @override
  String get selectRoute => 'Route';

  @override
  String get selectDate => 'Travel date';

  @override
  String get tripsTitle => 'Trips';

  @override
  String get myBookings => 'My bookings';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get languageToggle => 'Language';

  @override
  String get loading => 'Loading';

  @override
  String get retry => 'Retry';

  @override
  String get noTrips => 'No trips for this route and date.';

  @override
  String get loadError =>
      'Could not load trips. Check the connection and retry.';

  @override
  String get routesError =>
      'Could not load routes. Check the connection and retry.';

  @override
  String remainingSeats(int count) {
    return '$count seats left';
  }

  @override
  String get full => 'Full';

  @override
  String get departed => 'Departed';

  @override
  String get bookTrip => 'Book trip';

  @override
  String departureTime(String time) {
    return 'Departs $time IST';
  }

  @override
  String get passengerName => 'Passenger name';

  @override
  String get phoneNumber => 'Phone number';

  @override
  String get seats => 'Seats';

  @override
  String get submitBooking => 'Book seats';

  @override
  String get bookingInProgress => 'Booking seats';

  @override
  String get nameRequired => 'Enter the passenger name.';

  @override
  String get phoneInvalid => 'Enter a 10-digit Indian mobile number.';

  @override
  String get seatsInvalid => 'Enter at least 1 seat.';

  @override
  String seatsExceed(int count) {
    return 'Only $count seats are left.';
  }

  @override
  String get tripFull => 'This trip is full.';

  @override
  String get tripDeparted => 'This trip has already departed.';

  @override
  String bookingSuccess(int seats, int remaining) {
    return 'Booking confirmed for $seats seat(s). Remaining seats: $remaining.';
  }

  @override
  String get bookingFailed =>
      'Booking failed. Your details were kept so you can retry.';

  @override
  String bookingIdLabel(String id) {
    return 'Booking ID: $id';
  }

  @override
  String get backToTrips => 'Back to trips';

  @override
  String get lookupPhone => 'Phone number used for booking';

  @override
  String get searchBookings => 'Search bookings';

  @override
  String get noBookings => 'No bookings found for this phone number.';

  @override
  String get bookingsError => 'Could not load bookings. Retry.';

  @override
  String get statusConfirmed => 'Confirmed';

  @override
  String get statusCancelled => 'Cancelled';

  @override
  String get cancelBooking => 'Cancel booking';

  @override
  String get confirmCancelTitle => 'Cancel this booking?';

  @override
  String get confirmCancelBody =>
      'Seats will be released if cancellation succeeds.';

  @override
  String get confirmCancelYes => 'Cancel booking';

  @override
  String get confirmCancelNo => 'Keep booking';

  @override
  String get cancelFailed => 'Cancellation failed. The booking was restored.';

  @override
  String get cancelDeparted =>
      'This trip has already departed. Cancellation is closed.';

  @override
  String bookingSummary(
    String route,
    String date,
    String time,
    int seats,
    String status,
  ) {
    return '$route · $date · $time IST · $seats seat(s) · $status';
  }

  @override
  String get istNote => 'All times are shown in India Standard Time (IST).';

  @override
  String get semanticsRoute => 'Select shuttle route';

  @override
  String semanticsDate(String date) {
    return 'Select travel date $date';
  }

  @override
  String semanticsTrip(String time, int seats) {
    return 'Trip departing $time, $seats seats left';
  }

  @override
  String get semanticsBook => 'Book seats on this trip';

  @override
  String get semanticsRetry => 'Retry loading';

  @override
  String get semanticsSearch => 'Search bookings by phone number';

  @override
  String semanticsCancel(String id) {
    return 'Cancel booking $id';
  }

  @override
  String get semanticsLanguage => 'Switch language';

  @override
  String get semanticsMyBookings => 'Open my bookings';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get semanticsThemeToLight => 'Switch to light theme';

  @override
  String get semanticsThemeToDark => 'Switch to dark theme';

  @override
  String get shareBooking => 'Share booking';

  @override
  String get copyBookingLink => 'Copy link';

  @override
  String get bookingLinkCopied => 'Booking link copied.';

  @override
  String shareBookingMessage(String id, String phone, String link) {
    return 'TDB Shuttle booking $id\nPhone: $phone\nOpen this link to view the booking:\n$link';
  }

  @override
  String semanticsShareBooking(String id) {
    return 'Share booking $id';
  }

  @override
  String semanticsCopyBookingLink(String id) {
    return 'Copy booking link $id';
  }
}
