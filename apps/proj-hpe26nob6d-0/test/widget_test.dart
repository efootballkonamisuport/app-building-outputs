import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gametopup_sudan/main.dart';

void main() {
  testWidgets('GameTopUp storefront smoke test', (tester) async {
    await tester.pumpWidget(const GameTopUpApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('GameTopUp السودان'), findsOneWidget);
    expect(find.text('فري فاير'), findsOneWidget);
    expect(find.text('اشحن الآن'), findsOneWidget);
  });
}
