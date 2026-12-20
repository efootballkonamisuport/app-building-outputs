import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_28_1/app.dart';
import 'package:load_28_1/state/habit_store.dart';

void main() {
  testWidgets('shows the daily checklist and checks off a habit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    final HabitStore store = HabitStore(now: () => DateTime(2026, 12, 20, 9));
    addTearDown(store.dispose);

    await tester.pumpWidget(HabitTrackerApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Checklist'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('2 of 4 habits checked off'), findsOneWidget);

    final Finder todayScroll = find
        .descendant(
          of: find.byType(CustomScrollView).first,
          matching: find.byType(Scrollable),
        )
        .first;
    await tester.scrollUntilVisible(
      find.text('Move for 10 minutes'),
      220,
      scrollable: todayScroll,
    );
    await tester.ensureVisible(find.text('Move for 10 minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Move for 10 minutes'));
    await tester.pumpAndSettle();

    expect(store.completedOn(DateTime(2026, 12, 20)), 3);

    await tester.tap(find.byIcon(Icons.insights_outlined));
    await tester.pumpAndSettle();
    expect(find.text('Weekly consistency'), findsOneWidget);
  });
}
