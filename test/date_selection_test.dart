import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/test_app.dart';

Finder _horizontalDateScrollable() {
  return find.byWidgetPredicate(
    (widget) =>
        widget is Scrollable && widget.axisDirection == AxisDirection.right,
  );
}

void main() {
  setUp(() async {
    await prepareTestBindings();
  });

  testWidgets('selecting a later date keeps it selected and fully visible', (
    tester,
  ) async {
    await pumpApp(
      tester,
      api: buildApi(),
      locale: const Locale('ml'),
      size: const Size(400, 900),
    );

    final later = find.byKey(const Key('date-2026-12-26'));
    await tester.scrollUntilVisible(
      later,
      240,
      scrollable: _horizontalDateScrollable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(later);
    await tester.pumpAndSettle();

    expect(tester.widget<ChoiceChip>(later).selected, isTrue);
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('date-2026-12-23')))
          .selected,
      isFalse,
    );

    final rect = tester.getRect(later);
    expect(rect.left, greaterThanOrEqualTo(0));
    expect(rect.right, lessThanOrEqualTo(400));
    expect(
      find.byKey(const Key('trip-NLK-PMB-2026-12-26-0600')),
      findsOneWidget,
    );

    final last = find.byKey(const Key('date-2026-12-29'));
    await tester.scrollUntilVisible(
      last,
      240,
      scrollable: _horizontalDateScrollable(),
    );
    await tester.pumpAndSettle();
    await tester.tap(last);
    await tester.pumpAndSettle();

    expect(tester.widget<ChoiceChip>(last).selected, isTrue);
    final lastRect = tester.getRect(last);
    expect(lastRect.left, greaterThanOrEqualTo(0));
    expect(lastRect.right, lessThanOrEqualTo(400));
    expect(
      find.byKey(const Key('trip-NLK-PMB-2026-12-29-0600')),
      findsOneWidget,
    );

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.byKey(const Key('date-2026-12-26')))
          .selected,
      isTrue,
    );
    expect(
      find.byKey(const Key('trip-NLK-PMB-2026-12-26-0600')),
      findsOneWidget,
    );
  });
}
