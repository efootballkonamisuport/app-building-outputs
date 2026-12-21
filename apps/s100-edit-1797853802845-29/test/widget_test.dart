import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stress_29/main.dart';

void main() {
  testWidgets('daily checklist smoke test', (tester) async {
    await tester.pumpWidget(const Stress29App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Drink water'), findsOneWidget);
    expect(find.text('Read 10 minutes'), findsOneWidget);

    await tester.ensureVisible(find.text('Read 10 minutes'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Read 10 minutes'));
    await tester.pumpAndSettle();

    expect(find.text('2 of 3 done'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.widgetWithText(FilledButton, 'Add habit'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.widgetWithText(FilledButton, 'Add habit'), findsOneWidget);
  });
}
