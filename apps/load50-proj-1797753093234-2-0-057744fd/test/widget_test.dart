import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_2_0/main.dart';

void main() {
  testWidgets('daily checklist renders and toggles a habit', (tester) async {
    await tester.pumpWidget(const Load20App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Your checklist'), findsOneWidget);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('0 of 3 done'), findsOneWidget);

    await tester.tap(find.text('Drink water'));
    await tester.pumpAndSettle();

    expect(find.text('1 of 3 done'), findsOneWidget);
  });
}
