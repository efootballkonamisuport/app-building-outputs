import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:day_counter/app.dart';
import 'package:day_counter/l10n.dart';
import 'package:day_counter/state/app_settings.dart';
import 'package:day_counter/state/counter_store.dart';

void main() {
  testWidgets('Day Counter shows the home list and primary action', (
    WidgetTester tester,
  ) async {
    final store = CounterStore.seeded(
      arabic: false,
      now: DateTime(2026, 12, 23),
    );
    await tester.pumpWidget(
      DayCounterApp(
        store: store,
        settings: AppSettings(language: AppLanguage.english),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Day Counter'), findsWidgets);
    expect(find.text('Sara'), findsOneWidget);
    expect(find.text('New counter'), findsOneWidget);
    expect(find.byType(FilledButton), findsOneWidget);
  });
}
