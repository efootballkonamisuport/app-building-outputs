import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lensflow/main.dart';

void main() {
  testWidgets('LensFlow smoke: feed renders and grouped notifications open', (
    tester,
  ) async {
    await tester.pumpWidget(const LensFlowApp());
    await tester.pumpAndSettle();

    expect(find.text('LensFlow'), findsOneWidget);
    expect(find.textContaining('مساء الضوء'), findsOneWidget);
    expect(find.byKey(const Key('nav_home')), findsOneWidget);
    expect(find.byKey(const Key('compose_fab')), findsOneWidget);

    await tester.tap(find.byKey(const Key('nav_notifications')));
    await tester.pumpAndSettle();

    expect(find.text('الإشعارات'), findsOneWidget);
    expect(find.textContaining('مجموعات جديدة'), findsOneWidget);
    expect(find.textContaining('أرسلوا إعجابهم'), findsOneWidget);
  });
}
