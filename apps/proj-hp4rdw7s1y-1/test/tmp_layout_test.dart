import 'package:fireworks_fun/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final brightness in Brightness.values) {
    for (final logical in const [Size(360, 640), Size(320, 568)]) {
      testWidgets('layout ok $brightness $logical at 135%', (tester) async {
        tester.view.physicalSize = logical * 3.0;
        tester.view.devicePixelRatio = 3.0;
        tester.platformDispatcher.platformBrightnessTestValue = brightness;
        tester.platformDispatcher.textScaleFactorTestValue = 1.35;
        addTearDown(tester.view.reset);
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await tester.pumpWidget(const FireworksApp());
        await tester.pump();
        expect(tester.takeException(), isNull);
        expect(find.text('المفرقعات: 0'), findsOneWidget);

        await tester.tap(find.widgetWithText(FilledButton, 'أطلق مفرقعة'));
        await tester.pump();
        expect(find.text('المفرقعات: 1'), findsOneWidget);
        for (var i = 0; i < 220; i++) {
          await tester.pump(const Duration(milliseconds: 16));
        }
        expect(tester.takeException(), isNull);

        await tester.tapAt(tester.getCenter(find.byKey(const Key('fireworks-sky'))));
        await tester.pump();
        expect(find.text('المفرقعات: 2'), findsOneWidget);

        await tester.tap(find.widgetWithText(OutlinedButton, 'عرض تلقائي'));
        await tester.pump();
        expect(find.widgetWithText(OutlinedButton, 'إيقاف تلقائي'), findsOneWidget);
        for (var i = 0; i < 120; i++) {
          await tester.pump(const Duration(milliseconds: 32));
        }
        expect(find.text('المفرقعات: 2'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.tap(find.widgetWithText(OutlinedButton, 'إيقاف تلقائي'));
        await tester.pump();
        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
        expect(tester.takeException(), isNull);
      });
    }
  }
}
