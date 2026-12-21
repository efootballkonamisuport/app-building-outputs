import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_54/main.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
    expect(find.text('0 of 3 habits complete'), findsOneWidget);

    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 habits complete'), findsOneWidget);
  });
}
