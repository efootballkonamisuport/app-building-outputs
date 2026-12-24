import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('app renders the root navigation shell', (tester) async {
    await tester.pumpWidget(const MyLibraryApp());
    await tester.pump();
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('الرئيسية'), findsWidgets);
  });
}
