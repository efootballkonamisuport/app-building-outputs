import 'package:flutter_test/flutter_test.dart';
import 'package:stress_9/main.dart';

void main() {
  testWidgets('shows the daily checklist', (WidgetTester tester) async {
    await tester.pumpWidget(const StressNineApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily checklist'), findsOneWidget);
    expect(find.text('Stress 9'), findsWidgets);
  });
}
