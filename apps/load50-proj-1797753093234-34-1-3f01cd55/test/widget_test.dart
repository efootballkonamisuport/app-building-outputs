import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_34_1/app.dart';

void main() {
  testWidgets('shows the daily checklist after loading', (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Drink 8 glasses of water'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Drink 8 glasses of water'), findsOneWidget);
  });
}
