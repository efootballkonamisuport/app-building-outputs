import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_5_0/main.dart';

void main() {
  testWidgets('renders the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const LoadFiveOhApp());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Today'), findsWidgets);
    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Morning run'), findsWidgets);
  });
}
