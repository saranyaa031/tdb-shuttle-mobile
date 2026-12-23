import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  testWidgets('loads routes and trips on start', (tester) async {
    await pumpApp(tester, api: buildApi());
    expect(find.text('TDB Shuttle'), findsOneWidget);
    expect(find.byKey(const Key('routeDropdown')), findsOneWidget);
    expect(find.text('Trips'), findsOneWidget);
  });
}
