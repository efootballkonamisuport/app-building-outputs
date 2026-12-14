import 'package:flutter_test/flutter_test.dart';

import 'package:bound_b200_194/main.dart';

void main() {
  testWidgets('recipe box shows the list of recipes', (tester) async {
    await tester.pumpWidget(const RecipeBoxApp());
    await tester.pumpAndSettle();

    expect(find.text('Recipe Box'), findsOneWidget);
    expect(find.text('Creamy Tomato Pasta'), findsOneWidget);
    expect(find.text('Add recipe'), findsOneWidget);
  });
}
