import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_8_0/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.textContaining('habits complete today'), findsOneWidget);
  });
}
