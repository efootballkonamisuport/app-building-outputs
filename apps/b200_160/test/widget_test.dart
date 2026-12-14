import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_160/main.dart';

void main() {
  testWidgets('shows the workout log summary', (tester) async {
    await tester.pumpWidget(const WorkoutApp());

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Today\'s session'), findsOneWidget);
    expect(find.text('Add set'), findsOneWidget);
  });
}
