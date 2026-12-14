import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_039/main.dart';

void main() {
  testWidgets('recipe box lists recipes and opens a detail screen',
      (WidgetTester tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);

    await tester.tap(find.text('Fluffy Pancakes'));
    await tester.pumpAndSettle();

    expect(find.text('Ingredients'), findsOneWidget);
  });
}
