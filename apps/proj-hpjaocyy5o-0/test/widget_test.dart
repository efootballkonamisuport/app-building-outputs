import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('shows the sign-in screen with store branding', (tester) async {
    await tester.pumpWidget(const StoreApp());
    await tester.pumpAndSettle();

    expect(find.text('متجر إلكتروني'), findsOneWidget);
    expect(find.text('تسجيل الدخول'), findsWidgets);
    expect(find.text('متسوق'), findsOneWidget);
    expect(find.text('مسؤول'), findsOneWidget);
    expect(find.byIcon(Icons.storefront_rounded), findsOneWidget);
  });
}
