import 'package:flutter/widgets.dart';

import 'habit_store.dart';

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({super.key, required HabitStore store, required super.child})
    : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope = context
        .dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found in the widget tree.');
    return scope!.notifier!;
  }
}
