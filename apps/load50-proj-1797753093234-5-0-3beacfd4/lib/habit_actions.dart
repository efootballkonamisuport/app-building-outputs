import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'models/habit.dart';
import 'state/habit_store.dart';
import 'widgets/add_habit_sheet.dart';

Future<void> addHabitFromSheet(BuildContext context, HabitStore store) async {
  final HabitDraft? draft = await showAddHabitSheet(context);
  if (draft == null) {
    return;
  }
  store.addHabit(draft);
  HapticFeedback.mediumImpact();
  if (!context.mounted) {
    return;
  }
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('${draft.name} added to your checklist')),
  );
}

void toggleHabit(HabitStore store, Habit habit, DateTime date) {
  final bool wasDone = store.isDone(habit, date);
  HapticFeedback.selectionClick();
  store.toggle(habit, date);
  if (!wasDone) {
    HapticFeedback.lightImpact();
  }
}
