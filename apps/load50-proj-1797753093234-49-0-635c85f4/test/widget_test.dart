import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_49_0/main.dart';

void main() {
  testWidgets('renders the daily checklist at a larger text scale', (
    tester,
  ) async {
    tester.binding.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(
      tester.binding.platformDispatcher.clearTextScaleFactorTestValue,
    );

    await tester.pumpWidget(const LoadApp());
    await tester.pumpAndSettle();

    expect(find.text("Today's checklist"), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });
}
