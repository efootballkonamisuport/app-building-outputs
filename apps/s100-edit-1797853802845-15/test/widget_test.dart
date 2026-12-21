import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_15/main.dart';

void main() {
  testWidgets('shows the daily checklist shell', (tester) async {
    await tester.pumpWidget(const Stress15App());
    await tester.pumpAndSettle();

    expect(find.text('Stress 15'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
  });
}
