import 'package:flutter/widgets.dart';

import 'habit_store.dart';

class HabitStoreScope extends InheritedNotifier<HabitStore> {
  const HabitStoreScope({
    Key? key,
    required HabitStore store,
    required Widget child,
  }) : super(key: key, notifier: store, child: child);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitStoreScope>();
    assert(scope != null, 'HabitStoreScope is missing above this context.');
    return scope!.notifier!;
  }
}
