import 'package:flutter/foundation.dart';

import '../date_helpers.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;
  static const int _historyDays = 7;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  void _seed() {
    final today = dateOnly(DateTime.now());
    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-1',
        name: 'Morning run',
        emoji: '🏃',
        colorValue: 0xFF2E7D6B,
        completedDates: <DateTime>[
          addDays(today, -1),
          addDays(today, -2),
          addDays(today, -3),
          addDays(today, -5),
          addDays(today, -6),
        ],
      ),
      Habit(
        id: 'seed-2',
        name: 'Read 10 pages',
        emoji: '📖',
        colorValue: 0xFF4F5BD5,
        completedDates: <DateTime>[
          addDays(today, -1),
          addDays(today, -2),
          addDays(today, -4),
          addDays(today, -5),
        ],
      ),
      Habit(
        id: 'seed-3',
        name: 'Drink water',
        emoji: '💧',
        colorValue: 0xFF3A6EA5,
        completedDates: <DateTime>[
          addDays(today, -1),
          addDays(today, -2),
          addDays(today, -3),
          addDays(today, -4),
          addDays(today, -5),
          addDays(today, -6),
          addDays(today, -7),
        ],
      ),
      Habit(
        id: 'seed-4',
        name: 'Meditate',
        emoji: '🧘',
        colorValue: 0xFFB45309,
        completedDates: <DateTime>[
          addDays(today, -2),
          addDays(today, -4),
          addDays(today, -6),
        ],
      ),
    ]);
  }

  bool isDone(Habit habit, DateTime date) => habit.isDoneOn(date);

  int doneCount(DateTime date) =>
      _habits.where((Habit habit) => habit.isDoneOn(date)).length;

  double completion(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(date) / _habits.length;
  }

  void toggle(Habit habit, DateTime date) {
    final String key = dayKey(date);
    if (!habit.completed.remove(key)) {
      habit.completed.add(key);
    }
    notifyListeners();
  }

  Habit addHabit(HabitDraft draft) {
    _idCounter++;
    final Habit habit = Habit(
      id: 'habit-${DateTime.now().microsecondsSinceEpoch}-$_idCounter',
      name: draft.name.trim(),
      emoji: draft.emoji,
      colorValue: draft.colorValue,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int removeHabit(Habit habit) {
    final int index = _habits.indexWhere((Habit h) => h.id == habit.id);
    if (index == -1) {
      return -1;
    }
    _habits.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((Habit h) => h.id == habit.id)) {
      return;
    }
    final int target = index.clamp(0, _habits.length);
    _habits.insert(target, habit);
    notifyListeners();
  }

  /// Consecutive completed days ending today, or yesterday when today is not
  /// checked off yet.
  int currentStreak(Habit habit, {DateTime? from}) {
    final DateTime base = dateOnly(from ?? DateTime.now());
    DateTime cursor = base;
    if (!habit.isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (habit.isDoneOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  List<DateTime> lastSevenDays({DateTime? from}) {
    final DateTime base = dateOnly(from ?? DateTime.now());
    return List<DateTime>.generate(
      _historyDays,
      (int i) => addDays(base, -(6 - i)),
    );
  }

  int weekDoneCount(Habit habit, {DateTime? from}) => lastSevenDays(from: from)
      .where((DateTime date) => habit.isDoneOn(date))
      .length;

  int get historyDays => _historyDays;
}
