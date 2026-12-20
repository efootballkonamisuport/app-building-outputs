import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_26_0/main.dart';
import 'package:load_26_0/state/habit_tracker.dart';

void main() {
  testWidgets('daily checklist updates progress when a habit is checked off',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(412, 915);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final today = DateTime(2026, 12, 20, 9);
    final tracker = HabitTracker(clock: () => today);
    addTearDown(tracker.dispose);

    await tester.pumpWidget(Load260App(tracker: tracker));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Load 26-0'), findsWidgets);
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
    expect(find.text('1 of 3 complete'), findsOneWidget);

    await tester.tap(find.text('Read 10 minutes'));
    await tester.pumpAndSettle();

    final readHabit = tracker.habits.firstWhere(
      (habit) => habit.name == 'Read 10 minutes',
    );
    expect(tracker.isCompleted(readHabit.id, today), isTrue);
    expect(find.text('2 of 3 complete'), findsOneWidget);
  });
}
