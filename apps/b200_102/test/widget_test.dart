import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_102/main.dart';

void main() {
  testWidgets('renders the daily habit checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text("Today's Habits"), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('New habit'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
  });
}
