import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_015/main.dart';

void main() {
  testWidgets('shows the workout log home screen', (tester) async {
    await tester.pumpWidget(const WorkoutLogApp());
    await tester.pumpAndSettle();

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Push Day'), findsOneWidget);
    expect(find.text('New workout'), findsOneWidget);
  });
}
