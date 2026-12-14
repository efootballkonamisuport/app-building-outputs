import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_104/main.dart';

void main() {
  testWidgets('recipe box list renders core widgets', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Search recipes and ingredients'), findsOneWidget);
    expect(find.text('New recipe'), findsOneWidget);
    expect(find.text('Fluffy Pancakes'), findsOneWidget);
  });
}
