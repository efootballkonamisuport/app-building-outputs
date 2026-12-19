import 'package:flutter/widgets.dart';
import 'state/habit_store.dart';

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final HabitScope? scope =
        context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this widget.');
    return scope!.notifier!;
  }

  static HabitStore read(BuildContext context) {
    final HabitScope? scope =
        context.getInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this widget.');
    return scope!.notifier!;
  }
}
