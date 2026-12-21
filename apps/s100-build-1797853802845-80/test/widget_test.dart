import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:stress_80/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigation', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const Stress80App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 80'), findsOneWidget);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
  });
}
