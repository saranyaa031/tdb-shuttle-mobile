import 'package:flutter_test/flutter_test.dart';
import 'package:pilgrim_shuttle_bus_seat_app/main.dart';

void main() {
  testWidgets('setup app renders', (tester) async {
    await tester.pumpWidget(const TdbShuttleSetupApp());
    expect(find.text('TDB Shuttle setup'), findsOneWidget);
  });
}
