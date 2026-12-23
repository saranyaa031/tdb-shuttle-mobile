import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ml.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ml'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle'**
  String get appTitle;

  /// No description provided for @brandSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Nilakkal · Pamba · Erumeli'**
  String get brandSubtitle;

  /// No description provided for @selectRoute.
  ///
  /// In en, this message translates to:
  /// **'Route'**
  String get selectRoute;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Travel date'**
  String get selectDate;

  /// No description provided for @tripsTitle.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get tripsTitle;

  /// No description provided for @myBookings.
  ///
  /// In en, this message translates to:
  /// **'My bookings'**
  String get myBookings;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageMalayalam.
  ///
  /// In en, this message translates to:
  /// **'മലയാളം'**
  String get languageMalayalam;

  /// No description provided for @languageToggle.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageToggle;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading'**
  String get loading;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noTrips.
  ///
  /// In en, this message translates to:
  /// **'No trips for this route and date.'**
  String get noTrips;

  /// No description provided for @loadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load trips. Check the connection and retry.'**
  String get loadError;

  /// No description provided for @routesError.
  ///
  /// In en, this message translates to:
  /// **'Could not load routes. Check the connection and retry.'**
  String get routesError;

  /// No description provided for @remainingSeats.
  ///
  /// In en, this message translates to:
  /// **'{count} seats left'**
  String remainingSeats(int count);

  /// No description provided for @full.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get full;

  /// No description provided for @departed.
  ///
  /// In en, this message translates to:
  /// **'Departed'**
  String get departed;

  /// No description provided for @bookTrip.
  ///
  /// In en, this message translates to:
  /// **'Book trip'**
  String get bookTrip;

  /// No description provided for @departureTime.
  ///
  /// In en, this message translates to:
  /// **'Departs {time} IST'**
  String departureTime(String time);

  /// No description provided for @passengerName.
  ///
  /// In en, this message translates to:
  /// **'Passenger name'**
  String get passengerName;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get phoneNumber;

  /// No description provided for @seats.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get seats;

  /// No description provided for @submitBooking.
  ///
  /// In en, this message translates to:
  /// **'Book seats'**
  String get submitBooking;

  /// No description provided for @bookingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Booking seats'**
  String get bookingInProgress;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the passenger name.'**
  String get nameRequired;

  /// No description provided for @phoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit Indian mobile number.'**
  String get phoneInvalid;

  /// No description provided for @seatsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 seat.'**
  String get seatsInvalid;

  /// No description provided for @seatsExceed.
  ///
  /// In en, this message translates to:
  /// **'Only {count} seats are left.'**
  String seatsExceed(int count);

  /// No description provided for @tripFull.
  ///
  /// In en, this message translates to:
  /// **'This trip is full.'**
  String get tripFull;

  /// No description provided for @tripDeparted.
  ///
  /// In en, this message translates to:
  /// **'This trip has already departed.'**
  String get tripDeparted;

  /// No description provided for @bookingSuccess.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed for {seats} seat(s). Remaining seats: {remaining}.'**
  String bookingSuccess(int seats, int remaining);

  /// No description provided for @bookingFailed.
  ///
  /// In en, this message translates to:
  /// **'Booking failed. Your details were kept so you can retry.'**
  String get bookingFailed;

  /// No description provided for @bookingIdLabel.
  ///
  /// In en, this message translates to:
  /// **'Booking ID: {id}'**
  String bookingIdLabel(String id);

  /// No description provided for @backToTrips.
  ///
  /// In en, this message translates to:
  /// **'Back to trips'**
  String get backToTrips;

  /// No description provided for @lookupPhone.
  ///
  /// In en, this message translates to:
  /// **'Phone number used for booking'**
  String get lookupPhone;

  /// No description provided for @searchBookings.
  ///
  /// In en, this message translates to:
  /// **'Search bookings'**
  String get searchBookings;

  /// No description provided for @noBookings.
  ///
  /// In en, this message translates to:
  /// **'No bookings found for this phone number.'**
  String get noBookings;

  /// No description provided for @bookingsError.
  ///
  /// In en, this message translates to:
  /// **'Could not load bookings. Retry.'**
  String get bookingsError;

  /// No description provided for @statusConfirmed.
  ///
  /// In en, this message translates to:
  /// **'Confirmed'**
  String get statusConfirmed;

  /// No description provided for @statusCancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusCancelled;

  /// No description provided for @cancelBooking.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get cancelBooking;

  /// No description provided for @confirmCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get confirmCancelTitle;

  /// No description provided for @confirmCancelBody.
  ///
  /// In en, this message translates to:
  /// **'Seats will be released if cancellation succeeds.'**
  String get confirmCancelBody;

  /// No description provided for @confirmCancelYes.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get confirmCancelYes;

  /// No description provided for @confirmCancelNo.
  ///
  /// In en, this message translates to:
  /// **'Keep booking'**
  String get confirmCancelNo;

  /// No description provided for @cancelFailed.
  ///
  /// In en, this message translates to:
  /// **'Cancellation failed. The booking was restored.'**
  String get cancelFailed;

  /// No description provided for @cancelDeparted.
  ///
  /// In en, this message translates to:
  /// **'This trip has already departed. Cancellation is closed.'**
  String get cancelDeparted;

  /// No description provided for @bookingSummary.
  ///
  /// In en, this message translates to:
  /// **'{route} · {date} · {time} IST · {seats} seat(s) · {status}'**
  String bookingSummary(
    String route,
    String date,
    String time,
    int seats,
    String status,
  );

  /// No description provided for @istNote.
  ///
  /// In en, this message translates to:
  /// **'All times are shown in India Standard Time (IST).'**
  String get istNote;

  /// No description provided for @semanticsRoute.
  ///
  /// In en, this message translates to:
  /// **'Select shuttle route'**
  String get semanticsRoute;

  /// No description provided for @semanticsDate.
  ///
  /// In en, this message translates to:
  /// **'Select travel date {date}'**
  String semanticsDate(String date);

  /// No description provided for @semanticsTrip.
  ///
  /// In en, this message translates to:
  /// **'Trip departing {time}, {seats} seats left'**
  String semanticsTrip(String time, int seats);

  /// No description provided for @semanticsBook.
  ///
  /// In en, this message translates to:
  /// **'Book seats on this trip'**
  String get semanticsBook;

  /// No description provided for @semanticsRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry loading'**
  String get semanticsRetry;

  /// No description provided for @semanticsSearch.
  ///
  /// In en, this message translates to:
  /// **'Search bookings by phone number'**
  String get semanticsSearch;

  /// No description provided for @semanticsCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking {id}'**
  String semanticsCancel(String id);

  /// No description provided for @semanticsLanguage.
  ///
  /// In en, this message translates to:
  /// **'Switch language'**
  String get semanticsLanguage;

  /// No description provided for @semanticsMyBookings.
  ///
  /// In en, this message translates to:
  /// **'Open my bookings'**
  String get semanticsMyBookings;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @semanticsThemeToLight.
  ///
  /// In en, this message translates to:
  /// **'Switch to light theme'**
  String get semanticsThemeToLight;

  /// No description provided for @semanticsThemeToDark.
  ///
  /// In en, this message translates to:
  /// **'Switch to dark theme'**
  String get semanticsThemeToDark;

  /// No description provided for @shareBooking.
  ///
  /// In en, this message translates to:
  /// **'Share booking'**
  String get shareBooking;

  /// No description provided for @copyBookingLink.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get copyBookingLink;

  /// No description provided for @bookingLinkCopied.
  ///
  /// In en, this message translates to:
  /// **'Booking link copied.'**
  String get bookingLinkCopied;

  /// No description provided for @shareBookingMessage.
  ///
  /// In en, this message translates to:
  /// **'TDB Shuttle booking {id}\nPhone: {phone}\nOpen this link to view the booking:\n{link}'**
  String shareBookingMessage(String id, String phone, String link);

  /// No description provided for @semanticsShareBooking.
  ///
  /// In en, this message translates to:
  /// **'Share booking {id}'**
  String semanticsShareBooking(String id);

  /// No description provided for @semanticsCopyBookingLink.
  ///
  /// In en, this message translates to:
  /// **'Copy booking link {id}'**
  String semanticsCopyBookingLink(String id);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ml'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ml':
      return AppLocalizationsMl();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
