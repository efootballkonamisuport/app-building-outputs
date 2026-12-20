import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_0_0/main.dart';

void main() {
  testWidgets('checks off, adds, and navigates', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(420, 1000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Done today'), findsOneWidget);

    await tester.tap(find.text('Morning stretch'));
    await tester.pumpAndSettle();
    expect(find.text('Done today'), findsNWidgets(2));

    await tester.drag(find.byType(ListView).first, const Offset(0, -320));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('New habit'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Meditate');
    await tester.pump();
    await tester.tap(find.text('Add habit'));
    await tester.pumpAndSettle();
    expect(find.text('Added "Meditate"'), findsOneWidget);

    await tester.drag(find.byType(ListView).first, const Offset(0, -400));
    await tester.pumpAndSettle();
    expect(find.text('Meditate'), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
    expect(find.text('Last 7 days'), findsOneWidget);
    expect(find.text('Streaks'), findsOneWidget);

    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Haptic feedback'), findsOneWidget);
    await tester.tap(find.text('Haptic feedback'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
