import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_62/main.dart';

void main() {
  testWidgets('smoke test: checklist, checking a habit, and navigation',
      (WidgetTester tester) async {
    await tester.pumpWidget(const Stress62App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);

    await tester.tap(find.text('Drink 8 glasses of water'));
    await tester.pumpAndSettle();
    expect(find.text('1/4'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Weekly check-ins'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Build your routine'), findsOneWidget);
  });
}
