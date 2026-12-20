import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_0_0/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning stretch'), findsOneWidget);
  });
}
