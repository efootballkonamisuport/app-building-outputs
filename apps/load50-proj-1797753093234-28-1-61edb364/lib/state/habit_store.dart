import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? now, bool seed = true})
      : _now = now ?? DateTime.now {
    if (seed) {
      _seedDemo();
    }
  }

  final DateTime Function() _now;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextHabitNumber = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => _dateOnly(_now());

  bool isCompleted(String habitId, DateTime date) {
    return _completions[_dayKey(date)]?.contains(habitId) ?? false;
  }

  int completedOn(DateTime date) {
    final day = _completions[_dayKey(date)];
    if (day == null || day.isEmpty) {
      return 0;
    }
    return _habits.where((habit) => day.contains(habit.id)).length;
  }

  List<DateTime> get lastSevenDays {
    final end = today;
    return List<DateTime>.generate(
      7,
      (index) => DateTime(end.year, end.month, end.day - (6 - index)),
    );
  }

  int get weeklyCompleted {
    var total = 0;
    for (final day in lastSevenDays) {
      total += completedOn(day);
    }
    return total;
  }

  int get weeklyPossible => _habits.length * 7;

  double get weeklyConsistency {
    if (weeklyPossible == 0) {
      return 0;
    }
    return (weeklyCompleted / weeklyPossible).clamp(0.0, 1.0).toDouble();
  }

  int weeklyCountFor(String habitId) {
    return lastSevenDays.where((day) => isCompleted(habitId, day)).length;
  }

  int currentStreak(String habitId) {
    var cursor = today;
    if (!isCompleted(habitId, cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isCompleted(habitId, cursor)) {
      streak += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  void toggleCompletion(String habitId, DateTime date) {
    if (!_habits.any((habit) => habit.id == habitId)) {
      return;
    }
    final key = _dayKey(date);
    final day = _completions.putIfAbsent(key, () => <String>{});
    if (!day.add(habitId)) {
      day.remove(habitId);
      if (day.isEmpty) {
        _completions.remove(key);
      }
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required DayPart part,
  }) {
    final habit = Habit(
      id: 'habit-${_nextHabitNumber++}',
      name: name.trim(),
      icon: icon,
      part: part,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit.copyWith(name: habit.name.trim());
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    final countBefore = _habits.length;
    _habits.removeWhere((habit) => habit.id == habitId);
    if (_habits.length == countBefore) {
      return;
    }
    final emptyDays = <String>[];
    for (final entry in _completions.entries) {
      entry.value.remove(habitId);
      if (entry.value.isEmpty) {
        emptyDays.add(entry.key);
      }
    }
    for (final key in emptyDays) {
      _completions.remove(key);
    }
    notifyListeners();
  }

  void refreshDay() {
    notifyListeners();
  }

  static DateTime _dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static String _dayKey(DateTime value) {
    final year = value.year.toString().padLeft(4, '0');
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  void _seedDemo() {
    final anchor = today;
    final water = Habit(
      id: 'seed-water',
      name: 'Drink water',
      icon: Icons.water_drop_rounded,
      part: DayPart.morning,
    );
    final move = Habit(
      id: 'seed-move',
      name: 'Move for 10 minutes',
      icon: Icons.directions_walk_rounded,
      part: DayPart.afternoon,
    );
    final read = Habit(
      id: 'seed-read',
      name: 'Read 5 pages',
      icon: Icons.menu_book_rounded,
      part: DayPart.evening,
    );
    final tidy = Habit(
      id: 'seed-tidy',
      name: 'Tidy for 5 minutes',
      icon: Icons.cleaning_services_rounded,
      part: DayPart.evening,
    );
    _habits.addAll(<Habit>[water, move, read, tidy]);
    _nextHabitNumber = 5;

    void checkIn(Habit habit, List<int> daysAgo) {
      for (final offset in daysAgo) {
        final date = DateTime(anchor.year, anchor.month, anchor.day - offset);
        _completions.putIfAbsent(_dayKey(date), () => <String>{}).add(habit.id);
      }
    }

    checkIn(water, <int>[0, 1, 2, 3, 4, 5, 6]);
    checkIn(move, <int>[1, 2, 4, 6]);
    checkIn(read, <int>[1, 2, 3, 5, 6]);
    checkIn(tidy, <int>[0, 1, 2, 3, 4]);
  }
}
