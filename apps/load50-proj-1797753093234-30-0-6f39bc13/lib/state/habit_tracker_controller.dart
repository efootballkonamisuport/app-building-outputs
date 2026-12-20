import 'package:flutter/material.dart';

import '../models/habit.dart';

@immutable
class DaySummary {
  const DaySummary({
    required this.date,
    required this.completed,
    required this.due,
  });

  final DateTime date;
  final int completed;
  final int due;

  double get ratio => due == 0 ? 0 : completed / due;

  int get percent => (ratio * 100).round();
}

@immutable
class WeeklyOverview {
  const WeeklyOverview({
    required this.days,
    required this.completed,
    required this.due,
  });

  final List<DaySummary> days;
  final int completed;
  final int due;

  double get ratio => due == 0 ? 0 : completed / due;

  int get percent => (ratio * 100).round();
}

@immutable
class HabitWeekSummary {
  const HabitWeekSummary({required this.completed, required this.due});

  final int completed;
  final int due;

  double get ratio => due == 0 ? 0 : completed / due;

  int get percent => (ratio * 100).round();
}

/// In-memory state for the daily habit checklist.
class HabitTrackerController extends ChangeNotifier {
  HabitTrackerController({DateTime? now, bool seed = true})
      : _today = dateOnly(now ?? DateTime.now()) {
    if (seed) {
      _seedSampleData();
    }
  }

  static const int _recentDayCount = 7;

  final DateTime _today;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  int get completedToday =>
      _habits.where((Habit habit) => isCompleted(habit.id)).length;

  int get totalToday => _habits.length;

  double get todayProgress => totalToday == 0 ? 0 : completedToday / totalToday;

  int get remainingToday => totalToday - completedToday;

  bool get allDoneToday => hasHabits && remainingToday == 0;

  static DateTime dateOnly(DateTime value) {
    return DateTime(value.year, value.month, value.day);
  }

  static DateTime addDays(DateTime day, int delta) {
    return DateTime(day.year, day.month, day.day + delta);
  }

  static String dateKey(DateTime day) {
    final String month = day.month.toString().padLeft(2, '0');
    final String date = day.day.toString().padLeft(2, '0');
    return '${day.year.toString().padLeft(4, '0')}-$month-$date';
  }

  bool isCompleted(String habitId, [DateTime? day]) {
    final Set<String>? done = _completions[dateKey(day ?? _today)];
    return done != null && done.contains(habitId);
  }

  void toggleHabit(String habitId) {
    final bool exists = _habits.any((Habit habit) => habit.id == habitId);
    if (!exists) {
      return;
    }
    final String key = dateKey(_today);
    final Set<String> done = _completions.putIfAbsent(key, () => <String>{});
    if (!done.add(habitId)) {
      done.remove(habitId);
      if (done.isEmpty) {
        _completions.remove(key);
      }
    }
    notifyListeners();
  }

  bool nameExists(String name, {String? excludingId}) {
    final String normalized = name.trim().toLowerCase();
    return _habits.any(
      (Habit habit) =>
          habit.id != excludingId &&
          habit.name.trim().toLowerCase() == normalized,
    );
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required DayPart dayPart,
    required int tone,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      icon: icon,
      dayPart: dayPart,
      tone: tone.clamp(0, 2),
      createdAt: _today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  bool updateHabit({
    required String id,
    required String name,
    required IconData icon,
    required DayPart dayPart,
    required int tone,
  }) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    _habits[index] = _habits[index].copyWith(
      name: name.trim(),
      icon: icon,
      dayPart: dayPart,
      tone: tone.clamp(0, 2),
    );
    notifyListeners();
    return true;
  }

  void deleteHabit(String habitId) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == habitId);
    if (_habits.length == before) {
      return;
    }
    for (final Set<String> done in _completions.values) {
      done.remove(habitId);
    }
    _completions.removeWhere(
      (String _, Set<String> done) => done.isEmpty,
    );
    notifyListeners();
  }

  /// Counts consecutive completed days ending today, or yesterday when today
  /// has not been checked off yet.
  int currentStreak(String habitId) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return 0;
    }
    final Habit habit = _habits[index];
    if (habit.createdAt.isAfter(_today)) {
      return 0;
    }
    DateTime cursor = _today;
    if (!isCompleted(habitId, cursor)) {
      cursor = addDays(cursor, -1);
    }
    int streak = 0;
    while (!cursor.isBefore(habit.createdAt) && isCompleted(habitId, cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int longestStreakFor(String habitId) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return 0;
    }
    final Habit habit = _habits[index];
    if (habit.createdAt.isAfter(_today)) {
      return 0;
    }
    int best = 0;
    int run = 0;
    for (DateTime day = habit.createdAt;
        !day.isAfter(_today);
        day = addDays(day, 1)) {
      if (isCompleted(habitId, day)) {
        run++;
        if (run > best) {
          best = run;
        }
      } else {
        run = 0;
      }
    }
    return best;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = longestStreakFor(habit.id);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  /// Rolling seven-day window ending today, oldest day first.
  WeeklyOverview get recentWeek {
    final List<DaySummary> days = <DaySummary>[];
    int totalCompleted = 0;
    int totalDue = 0;
    for (int offset = _recentDayCount - 1; offset >= 0; offset--) {
      final DateTime day = addDays(_today, -offset);
      int completed = 0;
      int due = 0;
      for (final Habit habit in _habits) {
        if (day.isBefore(habit.createdAt)) {
          continue;
        }
        due++;
        if (isCompleted(habit.id, day)) {
          completed++;
        }
      }
      totalCompleted += completed;
      totalDue += due;
      days.add(DaySummary(date: day, completed: completed, due: due));
    }
    return WeeklyOverview(
      days: List<DaySummary>.unmodifiable(days),
      completed: totalCompleted,
      due: totalDue,
    );
  }

  HabitWeekSummary weekSummaryFor(String habitId) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    if (index == -1) {
      return const HabitWeekSummary(completed: 0, due: 0);
    }
    final Habit habit = _habits[index];
    int completed = 0;
    int due = 0;
    for (int offset = 0; offset < _recentDayCount; offset++) {
      final DateTime day = addDays(_today, -offset);
      if (day.isBefore(habit.createdAt)) {
        continue;
      }
      due++;
      if (isCompleted(habitId, day)) {
        completed++;
      }
    }
    return HabitWeekSummary(completed: completed, due: due);
  }

  void _seedSampleData() {
    final DateTime startedOn = addDays(_today, -29);
    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        icon: Icons.water_drop_rounded,
        dayPart: DayPart.morning,
        tone: 0,
        createdAt: startedOn,
      ),
      Habit(
        id: 'seed-stretch',
        name: 'Stretch for 10 minutes',
        icon: Icons.self_improvement_rounded,
        dayPart: DayPart.morning,
        tone: 2,
        createdAt: startedOn,
      ),
      Habit(
        id: 'seed-walk',
        name: 'Walk outside',
        icon: Icons.directions_walk_rounded,
        dayPart: DayPart.afternoon,
        tone: 1,
        createdAt: startedOn,
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        dayPart: DayPart.evening,
        tone: 0,
        createdAt: startedOn,
      ),
    ]);

    _seedCompletions('seed-water', <int>[
      27, 25, 24, 22, 21, 20, 19, 18, 16, 15, 14, //
      12, 11, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1, 0,
    ]);
    _seedCompletions('seed-stretch', <int>[
      26, 25, 24, 23, 21, 20, //
      17, 16, 15, 12, 11, 10, 9, 8, //
      6, 5, 3, 2, 1, 0,
    ]);
    _seedCompletions('seed-walk', <int>[
      26, 25, 22, 21, 18, 17, 16, 14, //
      12, 11, 10, 8, 7, 5, 4, 2, 1,
    ]);
    _seedCompletions('seed-read', <int>[
      27, 26, 25, 24, 22, 21, 19, 18, 17, //
      15, 14, 13, 12, 10, 9, 8, 7, 6, 5, 4, 3, 2, 1,
    ]);
  }

  void _seedCompletions(String habitId, List<int> daysAgo) {
    for (final int offset in daysAgo) {
      final DateTime day = addDays(_today, -offset);
      _completions.putIfAbsent(dateKey(day), () => <String>{}).add(habitId);
    }
  }
}
