import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitTrackerModel extends ChangeNotifier {
  HabitTrackerModel({DateTime? now, bool seedStarterHabits = true}) {
    if (seedStarterHabits) {
      _seed(now ?? DateTime.now());
    }
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => DateUtils.dateOnly(DateTime.now());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get completedToday => completedCountFor(today);

  double get todayProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedToday / _habits.length;
  }

  int get dayStreak {
    if (_habits.isEmpty) {
      return 0;
    }

    var cursor = today;
    if (completedCountFor(cursor) == 0) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (completedCountFor(cursor) > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestHabitStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = streakFor(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get weeklyCompleted {
    return lastDays(7).fold(0, (sum, day) => sum + day.completed);
  }

  int get weeklyPossible => _habits.length * 7;

  double get weeklyProgress {
    if (weeklyPossible == 0) {
      return 0;
    }
    return weeklyCompleted / weeklyPossible;
  }

  bool isCompletedOn(String habitId, DateTime date) {
    return _completions[_dateKey(date)]?.contains(habitId) ?? false;
  }

  bool isCompletedToday(String habitId) => isCompletedOn(habitId, today);

  int completedCountFor(DateTime date) {
    final completed = _completions[_dateKey(date)];
    if (completed == null || completed.isEmpty) {
      return 0;
    }
    return _habits.where((habit) => completed.contains(habit.id)).length;
  }

  int streakFor(Habit habit) {
    var cursor = today;
    if (!isCompletedOn(habit.id, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    var streak = 0;
    while (isCompletedOn(habit.id, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  List<DayProgress> lastDays(int count) {
    final days = <DayProgress>[];
    final end = today;
    for (var offset = count - 1; offset >= 0; offset--) {
      final date = end.subtract(Duration(days: offset));
      days.add(
        DayProgress(
          date: date,
          completed: completedCountFor(date),
          total: _habits.length,
        ),
      );
    }
    return days;
  }

  void toggleHabit(String habitId) {
    final key = _dateKey(today);
    final completed = _completions.putIfAbsent(key, () => <String>{});
    if (!completed.add(habitId)) {
      completed.remove(habitId);
    }
    if (completed.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  void addHabit(HabitDraft draft) {
    _habits.add(
      Habit(
        id: 'habit_${_nextId++}',
        title: draft.title,
        icon: draft.icon,
        toneIndex: draft.toneIndex,
        minutes: draft.minutes,
      ),
    );
    notifyListeners();
  }

  void updateHabit(String habitId, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      title: draft.title,
      icon: draft.icon,
      toneIndex: draft.toneIndex,
      minutes: draft.minutes,
    );
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    for (final completed in _completions.values) {
      completed.remove(habitId);
    }
    _completions.removeWhere((key, value) => value.isEmpty);
    notifyListeners();
  }

  void _seed(DateTime now) {
    final start = DateUtils.dateOnly(now);
    const starterHabits = <Habit>[
      Habit(
        id: 'morning_light',
        title: 'Morning sunlight',
        icon: Icons.wb_sunny_rounded,
        toneIndex: 1,
        minutes: 10,
      ),
      Habit(
        id: 'breathe',
        title: 'Breathe slowly',
        icon: Icons.self_improvement_rounded,
        toneIndex: 0,
        minutes: 5,
      ),
      Habit(
        id: 'walk',
        title: 'Step outside',
        icon: Icons.directions_walk_rounded,
        toneIndex: 3,
        minutes: 15,
      ),
      Habit(
        id: 'read',
        title: 'Read a few pages',
        icon: Icons.menu_book_rounded,
        toneIndex: 4,
        minutes: 10,
      ),
      Habit(
        id: 'unplug',
        title: 'Screen-free wind down',
        icon: Icons.nightlight_round,
        toneIndex: 2,
        minutes: 15,
      ),
    ];

    _habits.addAll(starterHabits);

    const completionsByDay = <int>[2, 4, 3, 5, 2, 4, 3];
    for (var offset = 0; offset < completionsByDay.length; offset++) {
      final date = start.subtract(Duration(days: offset));
      final count = completionsByDay[offset].clamp(0, _habits.length);
      _completions[_dateKey(date)] = _habits
          .take(count)
          .map((habit) => habit.id)
          .toSet();
    }
  }

  String _dateKey(DateTime date) {
    final day = DateUtils.dateOnly(date);
    return '${day.year.toString().padLeft(4, '0')}-'
        '${day.month.toString().padLeft(2, '0')}-'
        '${day.day.toString().padLeft(2, '0')}';
  }
}
