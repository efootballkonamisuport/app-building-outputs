import 'package:flutter_test/flutter_test.dart';
import 'package:load_36_1/main.dart';

void main() {
  testWidgets('shows the daily checklist and navigates between sections',
      (tester) async {
    await tester.pumpWidget(const HabitApp());
    await tester.pumpAndSettle();

    expect(find.text('Daily progress'), findsOneWidget);
    expect(find.text('Drink a glass of water'), findsOneWidget);
    expect(find.text("Today's checklist"), findsOneWidget);

    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();

    expect(find.text('LAST 7 DAYS'), findsOneWidget);
    expect(find.text('Streaks by habit'), findsOneWidget);

    await tester.tap(find.text('Habits'));
    await tester.pumpAndSettle();

    expect(find.text('New habit'), findsOneWidget);
    expect(find.text('5 daily habits'), findsOneWidget);
  });
}
