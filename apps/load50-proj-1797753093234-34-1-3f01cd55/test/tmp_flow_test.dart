import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_34_1/app.dart';

void main() {
  testWidgets('flows work at 135% text scale on a small phone', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const HabitApp());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    await tester.scrollUntilVisible(
      find.text('Daily checklist'),
      150,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Add habit'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Stretch for five minutes');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Add habit').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add habit').last);
    await tester.pumpAndSettle();
    expect(find.text('Stretch for five minutes'), findsOneWidget);

    await tester.tap(find.text('Stretch for five minutes'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Your week'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Habit streaks'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();
    expect(find.text('Your routine'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Stretch for five minutes'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    final deleteButton = find.byTooltip('Delete Stretch for five minutes');
    await tester.tap(deleteButton);
    await tester.pumpAndSettle();
    expect(find.text('Delete habit?'), findsOneWidget);
    await tester.tap(find.text('Delete'));
    await tester.pumpAndSettle();
    expect(find.text('Stretch for five minutes'), findsNothing);

    await tester.tap(find.text('Today'));
    await tester.pumpAndSettle();
  });
}
