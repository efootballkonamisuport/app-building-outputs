import 'dart:math';

import 'package:flutter/material.dart';

DateTime startOfDay(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

bool sameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final Set<String> completions;

  int get completionCount => completions.length;

  bool isDone(DateTime day) => completions.contains(dayKey(day));

  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (completions.remove(key)) {
      return false;
    }
    completions.add(key);
    return true;
  }

  int currentStreak(DateTime today) {
    var cursor = startOfDay(today);
    if (!isDone(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int bestStreak() {
    if (completions.isEmpty) {
      return 0;
    }
    final keys = completions.toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < keys.length; i += 1) {
      final previous = DateTime.parse(keys[i - 1]);
      final nextKey = dayKey(
        DateTime(previous.year, previous.month, previous.day + 1),
      );
      if (keys[i] == nextKey) {
        run += 1;
      } else {
        run = 1;
      }
      best = max(best, run);
    }
    return best;
  }
}

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.color,
  });

  final String name;
  final String emoji;
  final Color color;
}

class RemovedHabit {
  const RemovedHabit({required this.habit, required this.index});

  final Habit habit;
  final int index;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) : _now = startOfDay(now ?? DateTime.now()) {
    _selectedDate = _now;
    _seed(_now);
  }

  final DateTime _now;
  final List<Habit> _habits = <Habit>[];
  late DateTime _selectedDate;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  DateTime get today => _now;
  DateTime get selectedDate => _selectedDate;
  bool get isToday => sameDay(_selectedDate, _now);

  List<DateTime> get weekEndingSelected => List<DateTime>.generate(
        7,
        (index) => DateTime(
          _selectedDate.year,
          _selectedDate.month,
          _selectedDate.day - (6 - index),
        ),
      );

  List<DateTime> get lastSevenDays => List<DateTime>.generate(
        7,
        (index) => DateTime(
          _now.year,
          _now.month,
          _now.day - (6 - index),
        ),
      );

  int completedOn(DateTime day) => _habits.where((habit) => habit.isDone(day)).length;

  double completionFor(DateTime day) =>
      _habits.isEmpty ? 0 : completedOn(day) / _habits.length;

  int get totalCheckIns =>
      _habits.fold(0, (total, habit) => total + habit.completions.length);

  int get bestStreak =>
      _habits.fold(0, (best, habit) => max(best, habit.bestStreak()));

  int get currentBestStreak =>
      _habits.fold(0, (best, habit) => max(best, habit.currentStreak(_now)));

  int get perfectDays {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = <String>{};
    for (final habit in _habits) {
      days.addAll(habit.completions);
    }
    return days
        .where((key) => _habits.every((habit) => habit.completions.contains(key)))
        .length;
  }

  void selectDate(DateTime date) {
    final normalized = startOfDay(date);
    if (normalized.isAfter(_now) || sameDay(normalized, _selectedDate)) {
      return;
    }
    _selectedDate = normalized;
    notifyListeners();
  }

  void shiftDay(int amount) {
    selectDate(
      DateTime(_selectedDate.year, _selectedDate.month, _selectedDate.day + amount),
    );
  }

  void jumpToToday() => selectDate(_now);

  bool toggleHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final done = _habits[index].toggle(_selectedDate);
    notifyListeners();
    return done;
  }

  void addHabit(HabitDraft draft) {
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: draft.name,
        emoji: draft.emoji,
        color: draft.color,
      ),
    );
    notifyListeners();
  }

  void updateHabit(String id, HabitDraft draft) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    _habits[index]
      ..name = draft.name
      ..emoji = draft.emoji
      ..color = draft.color;
    notifyListeners();
  }

  RemovedHabit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final habit = _habits.removeAt(index);
    notifyListeners();
    return RemovedHabit(habit: habit, index: index);
  }

  void restoreHabit(RemovedHabit removed) {
    final index = removed.index.clamp(0, _habits.length);
    _habits.insert(index, removed.habit);
    notifyListeners();
  }

  void _seed(DateTime today) {
    _habits.addAll([
      Habit(
        id: 'habit-0',
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF00796B),
        completions: _daysAgo(today, const [0, 1, 2, 3]),
      ),
      Habit(
        id: 'habit-1',
        name: 'Move for 20 min',
        emoji: '🏃',
        color: const Color(0xFFB05B00),
        completions: _daysAgo(today, const [1, 2, 3]),
      ),
      Habit(
        id: 'habit-2',
        name: 'Read 10 pages',
        emoji: '📖',
        color: const Color(0xFF6750A4),
        completions: _daysAgo(today, const [1, 3, 5]),
      ),
    ]);
    _nextId = 3;
  }

  Set<String> _daysAgo(DateTime today, List<int> offsets) {
    return offsets
        .map(
          (offset) => dayKey(
            DateTime(today.year, today.month, today.day - offset),
          ),
        )
        .toSet();
  }
}
