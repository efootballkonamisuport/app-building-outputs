import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_33/main.dart';

void main() {
  testWidgets('shows the daily checklist with seeded habits', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress33App());
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('25%'), findsOneWidget);
  });

  testWidgets('toggling a habit updates the daily progress', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress33App());
    await tester.pumpAndSettle();

    expect(find.text('25%'), findsOneWidget);

    final habitFinder = find.text('Read 20 minutes');
    await tester.ensureVisible(habitFinder);
    await tester.pumpAndSettle();
    await tester.tap(habitFinder);
    await tester.pumpAndSettle();

    expect(find.text('50%'), findsOneWidget);
  });
}
