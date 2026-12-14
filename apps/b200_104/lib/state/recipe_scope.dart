import 'package:flutter/widgets.dart';

import 'recipe_box.dart';

class RecipeScope extends InheritedNotifier<RecipeBox> {
  const RecipeScope({
    super.key,
    required RecipeBox box,
    required super.child,
  }) : super(notifier: box);

  static RecipeBox of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<RecipeScope>();
    assert(scope != null, 'RecipeScope not found in context');
    return scope!.notifier!;
  }
}
