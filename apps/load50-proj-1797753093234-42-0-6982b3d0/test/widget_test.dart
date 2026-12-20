import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_42_0/main.dart';

void main() {
  testWidgets('shows today daily checklist with navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(FilledButton), findsWidgets);
  });
}
