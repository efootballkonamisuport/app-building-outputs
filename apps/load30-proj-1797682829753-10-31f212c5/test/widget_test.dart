import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_10/main.dart';

void main() {
  testWidgets('shows the daily checklist in the today tab', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
