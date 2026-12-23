import 'package:flutter/material.dart';

import '../core/storage/app_prefs.dart';

class LocaleController extends ChangeNotifier {
  LocaleController(this._prefs) : locale = Locale(_prefs.localeCode);

  final AppPrefs _prefs;
  Locale locale;

  Future<void> setLocale(Locale next) async {
    if (next == locale) {
      return;
    }
    locale = next;
    notifyListeners();
    await _prefs.saveLocale(next.languageCode);
  }

  Future<void> toggle() {
    final next = locale.languageCode == 'ml'
        ? const Locale('en')
        : const Locale('ml');
    return setLocale(next);
  }
}
