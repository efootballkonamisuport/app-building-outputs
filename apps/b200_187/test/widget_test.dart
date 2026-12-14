import 'package:bound_b200_187/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the daily habit checklist', (tester) async {
    await tester.pumpWidget(const HabitTrackerApp());

    expect(find.text('Habit Tracker'), findsOneWidget);
    expect(find.byIcon(Icons.add), findsOneWidget);
    expect(find.textContaining('completed'), findsOneWidget);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
