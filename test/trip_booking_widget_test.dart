import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  testWidgets('booking 3 of 10 seats leaves 7 and blocks extra seats', (
    tester,
  ) async {
    await pumpApp(tester, api: buildApi());

    const tripId = 'NLK-PMB-2026-12-23-1300';
    expect(find.text('10 seats left'), findsOneWidget);

    await tester.tap(find.byKey(const Key('trip-$tripId')));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('nameField')), 'Asha Nair');
    await tester.enterText(find.byKey(const Key('phoneField')), '9876543210');
    await tester.enterText(find.byKey(const Key('seatsField')), '3');
    await tester.tap(find.byKey(const Key('submitBooking')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('bookingSuccess')), findsOneWidget);
    expect(find.textContaining('Remaining seats: 7'), findsOneWidget);

    await tester.tap(find.byKey(const Key('backToTrips')));
    await tester.pumpAndSettle();
    expect(find.text('7 seats left'), findsOneWidget);

    await tester.tap(find.byKey(const Key('trip-$tripId')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('nameField')), 'Asha Nair');
    await tester.enterText(find.byKey(const Key('phoneField')), '9876543210');
    await tester.enterText(find.byKey(const Key('seatsField')), '8');
    await tester.tap(find.byKey(const Key('submitBooking')));
    await tester.pumpAndSettle();

    expect(find.text('Only 7 seats are left.'), findsOneWidget);
  });

  testWidgets('full and departed trips cannot be booked', (tester) async {
    await pumpApp(tester, api: buildApi());

    final departed = tester.widget<ListTile>(
      find.byKey(const Key('trip-NLK-PMB-2026-12-23-0600')),
    );
    expect(departed.enabled, isFalse);

    final full = tester.widget<ListTile>(
      find.byKey(const Key('trip-NLK-PMB-2026-12-23-1700')),
    );
    expect(full.enabled, isFalse);
  });
}
