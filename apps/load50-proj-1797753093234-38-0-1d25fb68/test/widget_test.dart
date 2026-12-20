import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:load_38_0/main.dart';
import 'package:load_38_0/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and toggles a habit', (tester) async {
    final store = HabitStore.seeded(now: DateTime(2026, 1, 15));
    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);

    final readHabit = store.habits.firstWhere((habit) => habit.id == 'read');
    expect(readHabit.isCompletedOn(store.today), isFalse);

    await tester.ensureVisible(find.text('Read 10 pages'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read 10 pages'));
    await tester.pumpAndSettle();

    expect(readHabit.isCompletedOn(store.today), isTrue);
  });
}
