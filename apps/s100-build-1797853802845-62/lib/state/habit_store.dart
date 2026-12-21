import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() : _habits = _seedHabits();

  final List<Habit> _habits;
  int _nextId = 100;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  bool isDone(Habit habit, DateTime date) =>
      habit.done.contains(dayKey(date));

  void toggle(Habit habit, DateTime date) {
    final key = dayKey(date);
    if (!habit.done.remove(key)) {
      habit.done.add(key);
    }
    notifyListeners();
  }

  void setAll(DateTime date, bool done) {
    final key = dayKey(date);
    for (final habit in _habits) {
      if (done) {
        habit.done.add(key);
      } else {
        habit.done.remove(key);
      }
    }
    notifyListeners();
  }

  Habit addHabit(String name, String emoji) {
    final habit = Habit(
      id: 'h${_nextId++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.insert(0, habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit
      ..name = name.trim()
      ..emoji = emoji;
    notifyListeners();
  }

  Habit removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
    return habit;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) {
      return;
    }
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }

  int completionsOn(DateTime date) {
    final key = dayKey(date);
    return _habits.where((habit) => habit.done.contains(key)).length;
  }

  double completionRate(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completionsOn(date) / _habits.length;
  }

  bool allDoneOn(DateTime date) =>
      _habits.isNotEmpty && completionsOn(date) == _habits.length;

  int currentStreak(Habit habit) {
    var cursor = dayOnly(DateTime.now());
    if (!isDone(habit, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var count = 0;
    while (isDone(habit, cursor) && count < 3660) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int bestStreak(Habit habit) {
    final keys = habit.done.toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final key in keys) {
      final date = utcFromKey(key);
      if (previous != null && date.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      best = math.max(best, run);
      previous = date;
    }
    return best;
  }

  int get bestStreakOverall {
    var best = 0;
    for (final habit in _habits) {
      best = math.max(best, bestStreak(habit));
    }
    return best;
  }

  int weeklyDone(Habit habit) {
    final today = dayOnly(DateTime.now());
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (isDone(habit, addDays(today, -i))) {
        count++;
      }
    }
    return count;
  }

  int get weeklyCheckIns {
    final today = dayOnly(DateTime.now());
    var count = 0;
    for (var i = 0; i < 7; i++) {
      count += completionsOn(addDays(today, -i));
    }
    return count;
  }

  int get perfectDaysThisWeek {
    final today = dayOnly(DateTime.now());
    var count = 0;
    for (var i = 0; i < 7; i++) {
      if (allDoneOn(addDays(today, -i))) {
        count++;
      }
    }
    return count;
  }

  static List<Habit> _seedHabits() {
    final today = dayOnly(DateTime.now());
    int daysAgo(int days) => dayKey(addDays(today, -days));

    return <Habit>[
      Habit(
        id: 'h1',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        done: <int>{daysAgo(1), daysAgo(2), daysAgo(3)},
      ),
      Habit(
        id: 'h2',
        name: 'Read 10 pages',
        emoji: '📖',
        done: <int>{daysAgo(1), daysAgo(2), daysAgo(4), daysAgo(5)},
      ),
      Habit(
        id: 'h3',
        name: 'Walk for 20 minutes',
        emoji: '🏃',
        done: <int>{daysAgo(2), daysAgo(4)},
      ),
      Habit(
        id: 'h4',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        done: <int>{daysAgo(1)},
      ),
    ];
  }
}
