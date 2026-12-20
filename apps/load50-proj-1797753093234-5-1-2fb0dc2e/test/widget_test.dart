import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_5_1/main.dart';

void main() {
  testWidgets('renders the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
  });
}
