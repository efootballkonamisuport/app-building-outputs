import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_test_23/app.dart';
import 'package:load_test_23/state/habit_store.dart';

void main() {
  testWidgets('habit checklist smoke test', (WidgetTester tester) async {
    final HabitStore store = HabitStore();
    store.load();

    await tester.pumpWidget(HabitApp(store: store));

    expect(find.text('Today'), findsWidgets);

    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('0 of 5 done'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();

    expect(find.text('1 of 5 done'), findsOneWidget);

    await tester.tap(find.text('Insights'));
    await tester.pumpAndSettle();

    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    expect(find.text('5 active habits'), findsOneWidget);
    expect(find.text('Add habit'), findsOneWidget);
  });
}
