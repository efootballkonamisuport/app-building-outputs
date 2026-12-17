import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/widgets/habit_card.dart';

void main() {
  testWidgets('shows the today dashboard and main navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pump(const Duration(milliseconds: 600));

    expect(find.byKey(const Key('today-screen')), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('عادات اليوم'), findsOneWidget);
    expect(find.byType(HabitCard), findsWidgets);
  });
}
