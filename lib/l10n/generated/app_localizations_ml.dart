// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Malayalam (`ml`).
class AppLocalizationsMl extends AppLocalizations {
  AppLocalizationsMl([String locale = 'ml']) : super(locale);

  @override
  String get appTitle => 'ടിഡിബി ഷട്ടിൽ';

  @override
  String get brandSubtitle => 'നിലയ്ക്കൽ · പമ്പ · എരുമേലി';

  @override
  String get selectRoute => 'റൂട്ട്';

  @override
  String get selectDate => 'യാത്രാ തീയതി';

  @override
  String get tripsTitle => 'ട്രിപ്പുകൾ';

  @override
  String get myBookings => 'എന്റെ ബുക്കിങ്ങുകൾ';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageMalayalam => 'മലയാളം';

  @override
  String get languageToggle => 'ഭാഷ';

  @override
  String get loading => 'ലോഡ് ചെയ്യുന്നു';

  @override
  String get retry => 'വീണ്ടും ശ്രമിക്കുക';

  @override
  String get noTrips => 'ഈ റൂട്ടിലും തീയതിയിലും ട്രിപ്പുകൾ ഇല്ല.';

  @override
  String get loadError =>
      'ട്രിപ്പുകൾ ലോഡ് ചെയ്യാനായില്ല. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get routesError =>
      'റൂട്ടുകൾ ലോഡ് ചെയ്യാനായില്ല. കണക്ഷൻ പരിശോധിച്ച് വീണ്ടും ശ്രമിക്കുക.';

  @override
  String remainingSeats(int count) {
    return '$count സീറ്റുകൾ ബാക്കി';
  }

  @override
  String get full => 'നിറഞ്ഞു';

  @override
  String get departed => 'പുറപ്പെട്ടു';

  @override
  String get bookTrip => 'ട്രിപ്പ് ബുക്ക് ചെയ്യുക';

  @override
  String departureTime(String time) {
    return 'പുറപ്പെടുന്നത് $time IST';
  }

  @override
  String get passengerName => 'യാത്രക്കാരന്റെ പേര്';

  @override
  String get phoneNumber => 'ഫോൺ നമ്പർ';

  @override
  String get seats => 'സീറ്റുകൾ';

  @override
  String get submitBooking => 'സീറ്റ് ബുക്ക് ചെയ്യുക';

  @override
  String get bookingInProgress => 'സീറ്റുകൾ ബുക്ക് ചെയ്യുന്നു';

  @override
  String get nameRequired => 'യാത്രക്കാരന്റെ പേര് നൽകുക.';

  @override
  String get phoneInvalid => '10 അക്ക ഇന്ത്യൻ മൊബൈൽ നമ്പർ നൽകുക.';

  @override
  String get seatsInvalid => 'കുറഞ്ഞത് 1 സീറ്റ് നൽകുക.';

  @override
  String seatsExceed(int count) {
    return '$count സീറ്റുകൾ മാത്രമേ ബാക്കിയുള്ളൂ.';
  }

  @override
  String get tripFull => 'ഈ ട്രിപ്പ് നിറഞ്ഞിരിക്കുന്നു.';

  @override
  String get tripDeparted => 'ഈ ട്രിപ്പ് ഇതിനകം പുറപ്പെട്ടു.';

  @override
  String bookingSuccess(int seats, int remaining) {
    return '$seats സീറ്റ് ബുക്കിംഗ് സ്ഥിരീകരിച്ചു. ബാക്കി സീറ്റുകൾ: $remaining.';
  }

  @override
  String get bookingFailed =>
      'ബുക്കിംഗ് പരാജയപ്പെട്ടു. വീണ്ടും ശ്രമിക്കാൻ നിങ്ങളുടെ വിവരങ്ങൾ സൂക്ഷിച്ചിട്ടുണ്ട്.';

  @override
  String bookingIdLabel(String id) {
    return 'ബുക്കിംഗ് ഐഡി: $id';
  }

  @override
  String get backToTrips => 'ട്രിപ്പുകളിലേക്ക് മടങ്ങുക';

  @override
  String get lookupPhone => 'ബുക്കിങ്ങിന് ഉപയോഗിച്ച ഫോൺ നമ്പർ';

  @override
  String get searchBookings => 'ബുക്കിങ്ങുകൾ തിരയുക';

  @override
  String get noBookings => 'ഈ ഫോൺ നമ്പറിൽ ബുക്കിങ്ങുകൾ കണ്ടെത്തിയില്ല.';

  @override
  String get bookingsError =>
      'ബുക്കിങ്ങുകൾ ലോഡ് ചെയ്യാനായില്ല. വീണ്ടും ശ്രമിക്കുക.';

  @override
  String get statusConfirmed => 'സ്ഥിരീകരിച്ചു';

  @override
  String get statusCancelled => 'റദ്ദാക്കി';

  @override
  String get cancelBooking => 'ബുക്കിംഗ് റദ്ദാക്കുക';

  @override
  String get confirmCancelTitle => 'ഈ ബുക്കിംഗ് റദ്ദാക്കണോ?';

  @override
  String get confirmCancelBody =>
      'റദ്ദാക്കൽ വിജയിച്ചാൽ സീറ്റുകൾ തിരികെ ലഭ്യമാകും.';

  @override
  String get confirmCancelYes => 'ബുക്കിംഗ് റദ്ദാക്കുക';

  @override
  String get confirmCancelNo => 'ബുക്കിംഗ് നിലനിർത്തുക';

  @override
  String get cancelFailed =>
      'റദ്ദാക്കൽ പരാജയപ്പെട്ടു. ബുക്കിംഗ് പുനഃസ്ഥാപിച്ചു.';

  @override
  String get cancelDeparted =>
      'ഈ ട്രിപ്പ് ഇതിനകം പുറപ്പെട്ടു. റദ്ദാക്കൽ അടച്ചിരിക്കുന്നു.';

  @override
  String bookingSummary(
    String route,
    String date,
    String time,
    int seats,
    String status,
  ) {
    return '$route · $date · $time IST · $seats സീറ്റ് · $status';
  }

  @override
  String get istNote => 'എല്ലാ സമയവും ഇന്ത്യൻ സ്റ്റാൻഡേർഡ് സമയത്തിലാണ് (IST).';

  @override
  String get semanticsRoute => 'ഷട്ടിൽ റൂട്ട് തിരഞ്ഞെടുക്കുക';

  @override
  String semanticsDate(String date) {
    return 'യാത്രാ തീയതി $date തിരഞ്ഞെടുക്കുക';
  }

  @override
  String semanticsTrip(String time, int seats) {
    return '$time-ന് പുറപ്പെടുന്ന ട്രിപ്പ്, $seats സീറ്റുകൾ ബാക്കി';
  }

  @override
  String get semanticsBook => 'ഈ ട്രിപ്പിൽ സീറ്റ് ബുക്ക് ചെയ്യുക';

  @override
  String get semanticsRetry => 'വീണ്ടും ലോഡ് ചെയ്യുക';

  @override
  String get semanticsSearch => 'ഫോൺ നമ്പർ ഉപയോഗിച്ച് ബുക്കിങ്ങുകൾ തിരയുക';

  @override
  String semanticsCancel(String id) {
    return 'ബുക്കിംഗ് $id റദ്ദാക്കുക';
  }

  @override
  String get semanticsLanguage => 'ഭാഷ മാറ്റുക';

  @override
  String get semanticsMyBookings => 'എന്റെ ബുക്കിങ്ങുകൾ തുറക്കുക';

  @override
  String get themeLight => 'ലൈറ്റ്';

  @override
  String get themeDark => 'ഡാർക്ക്';

  @override
  String get semanticsThemeToLight => 'ലൈറ്റ് തീമിലേക്ക് മാറ്റുക';

  @override
  String get semanticsThemeToDark => 'ഡാർക്ക് തീമിലേക്ക് മാറ്റുക';

  @override
  String get shareBooking => 'ബുക്കിംഗ് പങ്കിടുക';

  @override
  String get copyBookingLink => 'ലിങ്ക് പകർത്തുക';

  @override
  String get bookingLinkCopied => 'ബുക്കിംഗ് ലിങ്ക് പകർത്തി.';

  @override
  String shareBookingMessage(String id, String phone, String link) {
    return 'ടിഡിബി ഷട്ടിൽ ബുക്കിംഗ് $id\nഫോൺ: $phone\nബുക്കിംഗ് കാണാൻ ഈ ലിങ്ക് തുറക്കുക:\n$link';
  }

  @override
  String semanticsShareBooking(String id) {
    return 'ബുക്കിംഗ് $id പങ്കിടുക';
  }

  @override
  String semanticsCopyBookingLink(String id) {
    return 'ബുക്കിംഗ് ലിങ്ക് $id പകർത്തുക';
  }
}
