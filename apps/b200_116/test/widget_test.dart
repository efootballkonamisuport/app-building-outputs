import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_116/main.dart';

void main() {
  testWidgets('notes list loads and the add note screen opens', (tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.text('Notes'), findsOneWidget);
    expect(find.text('Welcome'), findsOneWidget);
    expect(find.byIcon(Icons.note_add_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.note_add_outlined));
    await tester.pumpAndSettle();

    expect(find.text('New note'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
  });
}
