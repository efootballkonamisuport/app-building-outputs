import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_016/main.dart';

void main() {
  testWidgets('shows the notes list and can add a note', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
    expect(find.text('Welcome to your notes'), findsOneWidget);

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'My first note');
    await tester.enterText(find.byType(TextField).last, 'Written from a test.');
    await tester.tap(find.widgetWithText(FilledButton, 'Add note'));
    await tester.pumpAndSettle();

    expect(find.text('My first note'), findsOneWidget);
    expect(find.text('Written from a test.'), findsOneWidget);
  });
}
