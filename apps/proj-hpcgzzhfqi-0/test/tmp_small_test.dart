import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/reader_page.dart';

void setView(
  WidgetTester tester, {
  double width = 320,
  double height = 640,
  Brightness brightness = Brightness.light,
}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = 1.35;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  tester.platformDispatcher.platformBrightnessTestValue = brightness;
  addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
}

void main() {
  testWidgets('small dark screen: library, search, sheets, downloads', (tester) async {
    setView(tester, brightness: Brightness.dark);
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();
    final context = tester.element(find.byType(NavigationBar));
    expect(Theme.of(context).brightness, Brightness.dark);

    await tester.tap(find.text('البحث'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('رحلات').first);
    await tester.pumpAndSettle();
    expect(find.text('رحلة ابن بطوطة'), findsOneWidget);

    await tester.tap(find.text('رحلة ابن بطوطة'));
    await tester.pumpAndSettle();
    expect(find.text('تحميل للقراءة دون إنترنت'), findsOneWidget);
    await tester.tap(find.text('تحميل للقراءة دون إنترنت'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('جارٍ التحميل'), findsWidgets);
    await tester.pump(const Duration(milliseconds: 1300));
    await tester.pumpAndSettle();
    expect(find.text('اقرأ الآن'), findsOneWidget);

    Navigator.of(tester.element(find.text('اقرأ الآن'))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('مسح البحث'));
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await tester.tap(find.text('التنزيلات'));
    await tester.pumpAndSettle();
    expect(find.text('جاهز دون إنترنت'), findsOneWidget);
    expect(find.text('رحلة ابن بطوطة'), findsOneWidget);

    await tester.tap(find.byTooltip('اقرأ الكتاب'));
    await tester.pumpAndSettle();
    expect(find.byType(ReaderPage), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
  });

  testWidgets('small light screen: read from featured, settings', (tester) async {
    setView(tester);
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ القراءة'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('قراءة فورية دون تحميل'));
    await tester.pumpAndSettle();
    expect(find.byType(ReaderPage), findsOneWidget);
    await tester.tap(find.byTooltip('إعدادات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('إعدادات القراءة'), findsOneWidget);
    final slider = find.byType(Slider).first;
    await tester.drag(slider, const Offset(80, 0));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.byType(Slider).first)).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('أكمل القراءة'), findsOneWidget);
  });

  testWidgets('search empty and clear', (tester) async {
    setView(tester, brightness: Brightness.dark);
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('البحث'));
    await tester.pumpAndSettle();
    expect(find.text('اقتراحات للاستكشاف'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'لا يوجد');
    await tester.pumpAndSettle();
    expect(find.text('لم نعثر على نتائج'), findsOneWidget);
    await tester.tap(find.text('مسح البحث').first);
    await tester.pumpAndSettle();
    expect(find.text('اقتراحات للاستكشاف'), findsOneWidget);
  });
}
