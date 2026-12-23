import 'package:flutter_test/flutter_test.dart';
import 'package:rtx/main.dart';

void main() {
  testWidgets('rtx shows the control center and its primary actions', (
    tester,
  ) async {
    await tester.pumpWidget(const RtxApp());
    await tester.pumpAndSettle();

    expect(find.text('RTX'), findsOneWidget);
    expect(find.text('جاهز للاستقبال'), findsOneWidget);
    expect(find.text('ربط جهاز جديد'), findsOneWidget);
    expect(find.text('الأجهزة'), findsOneWidget);
    expect(find.text('الملفات'), findsOneWidget);
  });
}
