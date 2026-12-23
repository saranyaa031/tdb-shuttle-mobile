import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/core/routing/booking_link.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  test('booking page deep link uses the P2 trips route and date', () {
    expect(
      tripsDeepLink(routeId: 'NLK-PMB', dateIst: DateTime(2026, 12, 27)),
      'tdbshuttle://trips?route=NLK-PMB&date=2026-12-27',
    );
  });

  testWidgets('main booking page shows the shareable trips deep link', (
    tester,
  ) async {
    await pumpApp(tester, api: buildApi());

    await tester.fling(find.byType(ListView).first, const Offset(0, -800), 1000);
    await tester.pumpAndSettle();
    final share = find.byKey(const Key('shareBookingPage'));
    expect(share, findsOneWidget);
    expect(
      find.text('tdbshuttle://trips?route=NLK-PMB&date=2026-12-23'),
      findsOneWidget,
    );
  });

  testWidgets(
    'copy booking page link puts the trips deep link on the clipboard',
    (tester) async {
      String? clipboardText;
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            clipboardText = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(() {
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        );
      });

    await pumpApp(tester, api: buildApi());
    await tester.fling(find.byType(ListView).first, const Offset(0, -800), 1000);
    await tester.pumpAndSettle();
    final copy = find.byKey(const Key('copyBookingPageLink'));
    await tester.tap(copy);
    await tester.pumpAndSettle();

      expect(clipboardText, 'tdbshuttle://trips?route=NLK-PMB&date=2026-12-23');
      expect(find.text('Booking page link copied.'), findsOneWidget);
    },
  );
}
