import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_app/main.dart';
import 'package:flutter_app/screens/reader_page.dart';

void setUpView(WidgetTester tester, {double width = 390, double height = 844}) {
  tester.view.physicalSize = Size(width * 3, height * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
  tester.platformDispatcher.textScaleFactorTestValue = 1.35;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

void main() {
  testWidgets('flow: details, download, read, finish', (tester) async {
    setUpView(tester);
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('ابدأ القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('تحميل للقراءة دون إنترنت'), findsOneWidget);
    expect(find.text('قراءة فورية دون تحميل'), findsOneWidget);

    await tester.tap(find.text('تحميل للقراءة دون إنترنت'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('جارٍ التحميل'), findsOneWidget);
    await tester.tap(find.text('إيقاف التحميل'));
    await tester.pumpAndSettle();
    expect(find.text('تحميل للقراءة دون إنترنت'), findsOneWidget);

    await tester.tap(find.text('تحميل للقراءة دون إنترنت'));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('اقرأ الآن'), findsOneWidget);

    await tester.tap(find.text('اقرأ الآن'));
    await tester.pumpAndSettle();
    expect(find.byType(ReaderPage), findsOneWidget);

    await tester.tap(find.byTooltip('إعدادات القراءة'));
    await tester.pumpAndSettle();
    expect(find.text('إعدادات القراءة'), findsOneWidget);
    await tester.drag(
      find.descendant(
        of: find.byType(DraggableScrollableSheet).last,
        matching: find.byType(ListView),
      ),
      const Offset(0, -320),
    );
    await tester.pumpAndSettle();
    expect(find.text('إعادة الضبط'), findsOneWidget);
    await tester.tap(find.text('إعادة الضبط'));
    await tester.pumpAndSettle();
    Navigator.of(tester.element(find.text('إعادة الضبط'))).pop();
    await tester.pumpAndSettle();

    final scroll = find.descendant(
      of: find.byType(ReaderPage),
      matching: find.byType(CustomScrollView),
    );
    await tester.fling(scroll, const Offset(0, -3500), 4000);
    await tester.pumpAndSettle();
    await tester.fling(scroll, const Offset(0, -3500), 4000);
    await tester.pumpAndSettle();
    await tester.fling(scroll, const Offset(0, -3500), 4000);
    await tester.pumpAndSettle();
    expect(find.text('إتمام القراءة'), findsOneWidget);
    await tester.tap(find.text('إتمام القراءة'));
    await tester.pumpAndSettle();

    expect(find.text('أتممت القراءة'), findsOneWidget);
    expect(find.text('اقرأ مجددًا'), findsOneWidget);
  });

  testWidgets('flow: search, downloads tab, remove', (tester) async {
    setUpView(tester);
    await tester.pumpWidget(const LibraryApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('البحث'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'بطوطة');
    await tester.pumpAndSettle();
    expect(find.text('رحلة ابن بطوطة'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'كلمة غير موجودة');
    await tester.pumpAndSettle();
    expect(find.text('لم نعثر على نتائج'), findsOneWidget);
    await tester.tap(find.text('مسح البحث').first);
    await tester.pumpAndSettle();
    expect(find.text('اقتراحات للاستكشاف'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'غموض');
    await tester.pumpAndSettle();
    expect(find.text('شرلوك هولمز: قضية هوية'), findsOneWidget);
    await tester.tap(find.text('شرلوك هولمز: قضية هوية'));
    await tester.pumpAndSettle();
    expect(find.text('تحميل للقراءة دون إنترنت'), findsOneWidget);
    await tester.tap(find.text('تحميل للقراءة دون إنترنت'));
    await tester.pump(const Duration(milliseconds: 1500));
    await tester.pumpAndSettle();
    expect(find.text('اقرأ الآن'), findsOneWidget);
    Navigator.of(tester.element(find.text('اقرأ الآن'))).pop();
    await tester.pumpAndSettle();
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();

    await tester.tap(find.text('التنزيلات'));
    await tester.pumpAndSettle();
    expect(find.text('جاهز دون إنترنت'), findsOneWidget);
    expect(find.text('شرلوك هولمز: قضية هوية'), findsOneWidget);
    await tester.tap(find.byTooltip('إزالة من التنزيلات'));
    await tester.pumpAndSettle();
    expect(find.text('لا كتب محفوظة بعد'), findsOneWidget);
  });
}
