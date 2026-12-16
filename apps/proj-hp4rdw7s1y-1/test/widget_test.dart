import 'package:fireworks_fun/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the fireworks screen and launches a firework', (tester) async {
    await tester.pumpWidget(const FireworksApp());

    expect(find.text('Fireworks Fun'), findsOneWidget);
    expect(find.byKey(const Key('fireworks-sky')), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'أطلق مفرقعة'), findsOneWidget);
    expect(find.text('المفرقعات: 0'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'أطلق مفرقعة'));
    await tester.pump();
    expect(find.text('المفرقعات: 1'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
