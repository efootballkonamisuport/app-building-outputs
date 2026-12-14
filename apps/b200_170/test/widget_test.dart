import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_170/main.dart';

void main() {
  testWidgets('home screen renders the workout log', (tester) async {
    await tester.pumpWidget(const WorkoutApp());
    await tester.pumpAndSettle();

    expect(find.text('Workout Log'), findsOneWidget);
    expect(find.text('Bench Press'), findsOneWidget);
  });
}
