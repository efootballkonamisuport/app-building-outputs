import 'package:flutter_test/flutter_test.dart';

import 'package:icon_probe/main.dart';

void main() {
  testWidgets('home shows the notes list and the compose action',
      (WidgetTester tester) async {
    await tester.pumpWidget(const IconProbeApp());
    await tester.pumpAndSettle();

    expect(find.text('Keep a thought.'), findsOneWidget);
    expect(find.text('New note'), findsOneWidget);
    expect(find.text('Weekend groceries'), findsOneWidget);
    expect(find.text('Pinned'), findsWidgets);
  });
}
