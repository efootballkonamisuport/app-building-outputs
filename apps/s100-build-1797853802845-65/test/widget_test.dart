import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_65/main.dart';

void main() {
  testWidgets('shows the daily checklist after loading', (tester) async {
    await tester.pumpWidget(const Stress65App());
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(Checkbox), findsWidgets);
    expect(find.text('Drink water'), findsOneWidget);
  });
}
