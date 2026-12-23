import 'package:flutter/material.dart';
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
}) async {
  tester.view.physicalSize = const Size(400, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final prefs = await loadPrefs();
  await tester.pumpWidget(
    TdbShuttleApp(
      prefs: prefs,
      api: api,
      nowIst: nowIst ?? frozenNow,
    ),
  );
  await tester.pumpAndSettle();
}
