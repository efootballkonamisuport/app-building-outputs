import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';

void main() {
  testWidgets('تظهر مكتبة النص وشريط التنقل الأساسي', (tester) async {
    tester.view.physicalSize = const Size(390 * 3, 844 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.platformDispatcher.textScaleFactorTestValue = 1.35;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();

    expect(find.text('مكتبة النص'), findsWidgets);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('المكتبة'), findsOneWidget);
  });
}
