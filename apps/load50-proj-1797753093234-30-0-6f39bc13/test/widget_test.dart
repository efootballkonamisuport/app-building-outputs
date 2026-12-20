import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:load_30_0/main.dart';

void main() {
  testWidgets('checks habits off the daily list', (WidgetTester tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const Load30App());
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byKey(const Key('today-progress-card')), findsOneWidget);
    expect(find.text('2 of 4'), findsOneWidget);

    final Finder walkTile = find.byKey(
      const ValueKey<String>('habit-tile-seed-walk'),
    );
    await tester.ensureVisible(walkTile);
    await tester.pumpAndSettle();
    await tester.tap(walkTile);
    await tester.pumpAndSettle();
    expect(find.text('3 of 4'), findsOneWidget);

    final Finder readTile = find.byKey(
      const ValueKey<String>('habit-tile-seed-read'),
    );
    await tester.ensureVisible(readTile);
    await tester.pumpAndSettle();
    await tester.tap(readTile);
    await tester.pumpAndSettle();
    expect(find.text('4 of 4'), findsOneWidget);
    expect(find.byKey(const Key('all-done-banner')), findsOneWidget);
  });
}
