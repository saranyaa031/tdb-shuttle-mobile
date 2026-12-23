import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/mock_shuttle_api.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/shuttle_api.dart';
import 'package:pilgrim_shuttle_bus_seat_app/app.dart';
import 'package:pilgrim_shuttle_bus_seat_app/core/storage/app_prefs.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime frozenNow() => DateTime(2026, 12, 23, 10);

Future<void> prepareTestBindings() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  await initializeDateFormatting('en');
  await initializeDateFormatting('ml');
}

MockShuttleApi buildApi({DateTime Function()? nowIst}) {
  return MockShuttleApi(
    failureRate: 0,
    minDelay: Duration.zero,
    maxDelay: Duration.zero,
    simulateNetwork: false,
    nowIst: nowIst ?? frozenNow,
  );
}

Future<AppPrefs> loadPrefs() => AppPrefs.load();

Future<void> pumpApp(
  WidgetTester tester, {
  required ShuttleApi api,
  DateTime Function()? nowIst,
  Size size = const Size(400, 900),
  double textScale = 1,
  Locale locale = const Locale('en'),
  String initialLocation = '/',
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

  final prefs = await loadPrefs();
  if (locale.languageCode != 'en') {
    await prefs.saveLocale(locale.languageCode);
  }

  await tester.pumpWidget(
    TdbShuttleApp(
      prefs: prefs,
      api: api,
      nowIst: nowIst ?? frozenNow,
      showSplash: false,
      initialLocation: initialLocation,
    ),
  );
  await tester.pumpAndSettle();
}
