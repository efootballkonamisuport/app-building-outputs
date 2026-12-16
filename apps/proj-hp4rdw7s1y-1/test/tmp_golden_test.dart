import 'package:fireworks_fun/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _run(WidgetTester tester, Brightness brightness) async {
  tester.view.physicalSize = const Size(390, 844) * 2.0;
  tester.view.devicePixelRatio = 2.0;
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
  await tester.pumpWidget(const FireworksApp());
  await tester.pump();
  final button = find.widgetWithText(FilledButton, 'أطلق مفرقعة');
  await tester.tap(button);
  await tester.pump();
  for (var i = 0; i < 22; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.tap(button);
  await tester.pump();
  for (var i = 0; i < 22; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.tap(button);
  await tester.pump();
  for (var i = 0; i < 22; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
  await tester.tap(button);
  await tester.pump();
  for (var i = 0; i < 36; i++) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

void main() {
  testWidgets('light shot', (tester) async {
    await _run(tester, Brightness.light);
    await expectLater(find.byType(Scaffold), matchesGoldenFile('tmp_light.png'));
    await tester.pumpWidget(const SizedBox.shrink());
  });
  testWidgets('dark shot', (tester) async {
    await _run(tester, Brightness.dark);
    await expectLater(find.byType(Scaffold), matchesGoldenFile('tmp_dark.png'));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
