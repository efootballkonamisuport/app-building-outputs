import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_57/habit_tracker_state.dart';
import 'package:stress_57/main.dart';

void main() {
  testWidgets('shows the daily checklist and main navigation', (tester) async {
    final state = HabitTrackerState(now: DateTime(2026, 12, 21, 9));
    addTearDown(state.dispose);

    await tester.pumpWidget(StressApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('Stress 57'), findsAtLeastNWidgets(1));
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink a glass of water'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Habits'), findsOneWidget);
    expect(find.text('Progress'), findsOneWidget);
  });

  testWidgets('checking a habit updates daily progress', (tester) async {
    final state = HabitTrackerState(now: DateTime(2026, 12, 21, 9));
    addTearDown(state.dispose);

    await tester.pumpWidget(StressApp(state: state));
    await tester.pumpAndSettle();

    expect(find.text('1 of 4 done'), findsOneWidget);
    await tester.tap(find.text('Drink a glass of water'));
    await tester.pumpAndSettle();

    expect(state.isCompleted('habit-1', state.today), isTrue);
    expect(find.text('2 of 4 done'), findsOneWidget);
    expect(find.text('50%'), findsOneWidget);
  });

  testWidgets('adds a habit from the new habit sheet', (tester) async {
    final state = HabitTrackerState(now: DateTime(2026, 12, 21, 9));
    addTearDown(state.dispose);

    await tester.pumpWidget(StressApp(state: state));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('Add another habit'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add another habit'));
    await tester.pumpAndSettle();

    expect(find.text('New habit'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Evening journal');
    await tester.ensureVisible(find.text('Add habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();

    expect(state.habits.length, 5);
    expect(state.habits.last.name, 'Evening journal');
    expect(find.text('New habit'), findsNothing);
  });

  testWidgets('edits and deletes a habit from its sheet', (tester) async {
    final state = HabitTrackerState(now: DateTime(2026, 12, 21, 9));
    addTearDown(state.dispose);

    await tester.pumpWidget(StressApp(state: state));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Edit Drink a glass of water'));
    await tester.pumpAndSettle();
    expect(find.text('Edit habit'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField), 'Drink more water');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Save changes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save changes'));
    await tester.pumpAndSettle();

    expect(state.habits.first.name, 'Drink more water');
    expect(find.text('Drink more water'), findsOneWidget);

    await tester.tap(find.byTooltip('Edit Drink more water'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Delete habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Delete habit'));
    await tester.pumpAndSettle();

    expect(find.text('Delete "Drink more water"?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();

    expect(state.habits.length, 3);
    expect(find.text('Drink more water'), findsNothing);
    expect(find.text('Edit habit'), findsNothing);
  });

  testWidgets('stays usable on a small phone at 135 percent text scale', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final state = HabitTrackerState(now: DateTime(2026, 12, 21, 9));
    addTearDown(state.dispose);

    await tester.pumpWidget(StressApp(state: state));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.scrollUntilVisible(
      find.text('Add another habit'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add another habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.enterText(find.byType(TextFormField), 'Morning stretch');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add habit'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(state.habits.length, 5);
    expect(tester.takeException(), isNull);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Your routines'), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.scrollUntilVisible(
      find.text('New habit'),
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('New habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsWidgets);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byTooltip('Close'));
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('This week'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('follows the system dark theme', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    final state = HabitTrackerState(now: DateTime(2026, 12, 21, 9));
    addTearDown(state.dispose);

    await tester.pumpWidget(StressApp(state: state));
    await tester.pumpAndSettle();

    final context = tester.element(find.text('Daily checklist'));
    expect(Theme.of(context).brightness, Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
