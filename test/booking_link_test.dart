import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/api/models.dart';
import 'package:pilgrim_shuttle_bus_seat_app/core/routing/booking_link.dart';

import 'helpers/test_app.dart';

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  test('booking deep link uses the normalized phone and booking id', () {
    expect(
      bookingDeepLink(phone: '09876543210', bookingId: 'BKG-0001'),
      'tdbshuttle://bookings?phone=9876543210&id=BKG-0001',
    );
  });

  testWidgets('booking deep link opens My bookings and shows the booking', (
    tester,
  ) async {
    final api = buildApi();
    await api.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-24-0600',
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 1,
        idempotencyKey: 'share-link',
      ),
    );

    await pumpApp(
      tester,
      api: api,
      initialLocation: 'tdbshuttle://bookings?phone=09876543210&id=BKG-0001',
    );

    expect(find.byKey(const Key('lookupPhoneField')), findsOneWidget);
    expect(find.byKey(const Key('booking-BKG-0001')), findsOneWidget);
    expect(find.byKey(const Key('shareBooking-BKG-0001')), findsOneWidget);
    expect(
      find.text('tdbshuttle://bookings?phone=9876543210&id=BKG-0001'),
      findsOneWidget,
    );
  });

  testWidgets('copy booking link puts the deep link on the clipboard', (
    tester,
  ) async {
    final api = buildApi();
    await api.createBooking(
      const CreateBookingRequest(
        tripId: 'NLK-PMB-2026-12-24-0600',
        passengerName: 'Asha',
        phone: '9876543210',
        seats: 1,
        idempotencyKey: 'copy-link',
      ),
    );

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

    await pumpApp(tester, api: api);
    await tester.tap(find.byKey(const Key('openBookings')));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('lookupPhoneField')),
      '9876543210',
    );
    await tester.tap(find.byKey(const Key('searchBookings')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('copyBookingLink-BKG-0001')));
    await tester.pumpAndSettle();

    expect(clipboardText, 'tdbshuttle://bookings?phone=9876543210&id=BKG-0001');
    expect(find.text('Booking link copied.'), findsOneWidget);
  });
}
