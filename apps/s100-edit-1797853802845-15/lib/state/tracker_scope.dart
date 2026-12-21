import 'package:flutter/widgets.dart';

import 'habit_tracker_model.dart';

class TrackerScope extends InheritedNotifier<HabitTrackerModel> {
  const TrackerScope({
    super.key,
    required HabitTrackerModel notifier,
    required super.child,
  }) : super(notifier: notifier);

  static HabitTrackerModel of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<TrackerScope>();
    assert(scope != null, 'TrackerScope was not found above this context.');
    return scope!.notifier!;
  }
}
