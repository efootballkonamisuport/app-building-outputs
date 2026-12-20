import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_18_1/main.dart';

void main() {
  testWidgets('daily checklist checks off a habit',
      (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('2 of 4 habits complete for today.'), findsOneWidget);

    await tester.dragUntilVisible(
      find.text('Read 10 pages'),
      find.byType(CustomScrollView).first,
      const Offset(0, -160),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, 500),
    );
    await tester.pumpAndSettle();

    expect(find.text('3 of 4 habits complete for today.'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
  });
}
