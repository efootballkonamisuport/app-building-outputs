import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_101/main.dart';

void main() {
  testWidgets('shows the notes list scaffold', (WidgetTester tester) async {
    await tester.pumpWidget(const NotesApp());

    expect(find.byType(Scaffold), findsOneWidget);
    expect(find.text('Notes'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsOneWidget);
  });
}
