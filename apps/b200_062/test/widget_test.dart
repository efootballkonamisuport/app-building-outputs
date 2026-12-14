import 'package:bound_b200_062/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('daily checklist renders', (tester) async {
    await tester.pumpWidget(const BoundApp());
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('habit-tracker-home')), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);
  });
}
