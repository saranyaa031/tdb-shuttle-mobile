import 'package:intl/intl.dart';

/// Asia/Kolkata has no daylight saving time, so IST is always UTC+05:30.
class IstClock {
  const IstClock._();

  static const Duration offset = Duration(hours: 5, minutes: 30);

  static DateTime Function() nowFn = now;

  static DateTime now() {
    final shifted = DateTime.now().toUtc().add(offset);
    return DateTime(
      shifted.year,
      shifted.month,
      shifted.day,
      shifted.hour,
      shifted.minute,
      shifted.second,
      shifted.millisecond,
    );
  }

  static DateTime dateOnly(DateTime ist) =>
      DateTime(ist.year, ist.month, ist.day);

  static String ymd(DateTime ist) {
    final y = ist.year.toString().padLeft(4, '0');
    final m = ist.month.toString().padLeft(2, '0');
    final d = ist.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime? parseYmd(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    final parts = value.split('-');
    if (parts.length != 3) {
      return null;
    }
    final year = int.tryParse(parts[0]);
    final month = int.tryParse(parts[1]);
    final day = int.tryParse(parts[2]);
    if (year == null || month == null || day == null) {
      return null;
    }
    return DateTime(year, month, day);
  }

  static String formatDate(DateTime ist, String locale) {
    return DateFormat.yMMMEd(locale).format(ist);
  }

  static String formatTime(DateTime ist, String locale) {
    return DateFormat.jm(locale).format(ist);
  }
}
