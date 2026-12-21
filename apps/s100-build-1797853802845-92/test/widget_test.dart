import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_92/main.dart';
import 'package:stress_92/state/habit_store.dart';
import 'package:stress_92/widgets/add_habit_sheet.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (tester) async {
    await tester.pumpWidget(const Stress92App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 92'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(3));
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });

  testWidgets('checks a habit off and adds a new one', (tester) async {
    final store = HabitStore.seeded(clock: () => DateTime(2026, 12, 21, 9));
    addTearDown(store.dispose);

    await tester.pumpWidget(Stress92App(store: store));
    await tester.pumpAndSettle();

    expect(find.text('2/3'), findsOneWidget);

    await tester.tap(find.byType(Checkbox).at(1));
    await tester.pumpAndSettle();

    expect(find.text('3/3'), findsOneWidget);
    expect(find.text('All done for today'), findsOneWidget);

    await tester.drag(
      find.byType(CustomScrollView).first,
      const Offset(0, -500),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Stretch for 5 minutes');
    await tester.pumpAndSettle();

    final sheetButton = find.descendant(
      of: find.byType(AddHabitSheet),
      matching: find.text('Add habit'),
    );
    await tester.tap(sheetButton);
    await tester.pumpAndSettle();

    expect(find.text('Stretch for 5 minutes'), findsOneWidget);
    expect(find.byType(Checkbox), findsNWidgets(4));
  });
}
