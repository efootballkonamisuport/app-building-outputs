import 'package:bound_b200_105/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('shows the workout log home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text("Today's Workout"), findsOneWidget);
    expect(find.text('Add exercise'), findsWidgets);
  });
}
