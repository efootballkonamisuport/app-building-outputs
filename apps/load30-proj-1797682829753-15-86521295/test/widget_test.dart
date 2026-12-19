import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_15/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks a habit off', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('0 of 3 habits complete'), findsOneWidget);

    final checkbox = find.byKey(
      const ValueKey<String>('habit-checkbox-drink-water-seed'),
    );
    await tester.ensureVisible(checkbox);
    await tester.tap(checkbox);
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 habits complete'), findsOneWidget);
  });
}
