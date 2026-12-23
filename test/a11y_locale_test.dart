import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  testWidgets('Malayalam labels and large text scale do not overflow', (
    tester,
  ) async {
    await pumpApp(
      tester,
      api: buildApi(),
      textScale: 2,
      locale: const Locale('ml'),
    );

    expect(find.text('റൂട്ട്'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final trip = find.byKey(const Key('trip-NLK-PMB-2026-12-23-1300'));
    await tester.ensureVisible(trip);
    await tester.pumpAndSettle();
    await tester.tap(trip);
    await tester.pumpAndSettle();
    expect(find.text('സീറ്റ് ബുക്ക് ചെയ്യുക'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final button = tester.getSize(find.byKey(const Key('submitBooking')));
    expect(button.height, greaterThanOrEqualTo(48));
  });
}
