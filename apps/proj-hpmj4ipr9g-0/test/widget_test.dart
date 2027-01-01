import 'package:flutter_test/flutter_test.dart';
import 'package:study_notes/main.dart';

void main() {
  testWidgets('shows the study notebook home with seeded notes', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const StudyNotesApp());
    await tester.pumpAndSettle();

    expect(find.text('مفكرة مراجعات'), findsOneWidget);
    expect(find.text('ملاحظاتك'), findsOneWidget);
    expect(find.text('ملاحظة جديدة'), findsOneWidget);
    expect(find.text('قوانين نيوتن للحركة'), findsOneWidget);
  });
}
