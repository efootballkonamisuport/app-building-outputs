import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class DaySummary {
  const DaySummary({
    required this.completed,
    required this.total,
  });

  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;

  bool get isEmpty => total == 0;

  bool get isComplete => total > 0 && completed == total;
}

class RemovedHabit {
  const RemovedHabit({required this.habit, required this.index});

  final Habit habit;
  final int index;
}

class HabitStore extends ChangeNotifier {
  HabitStore({
    DateTime? today,
    List<Habit>? initialHabits,
  }) : _today = dateOnly(today ?? DateTime.now()) {
    _habits = initialHabits == null
        ? _buildSampleHabits(_today)
        : List<Habit>.of(initialHabits);
    _nextId = _habits.length + 1;
  }

  final DateTime _today;
  late List<Habit> _habits;
  late int _nextId;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalCount => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  int get remainingToday => totalCount - completedToday;

  double get todayProgress => totalCount == 0 ? 0 : completedToday / totalCount;

  int get todayPercent => (todayProgress * 100).round();

  bool get allDoneToday => totalCount > 0 && completedToday == totalCount;

  List<DateTime> get lastSevenDays =>
      List<DateTime>.generate(7, (index) => addCalendarDays(_today, index - 6));

  int get weeklyCompleted {
    var total = 0;
    for (final day in lastSevenDays) {
      total += summaryFor(day).completed;
    }
    return total;
  }

  int get weeklyPossible {
    var total = 0;
    for (final day in lastSevenDays) {
      total += summaryFor(day).total;
    }
    return total;
  }

  double get weeklyProgress =>
      weeklyPossible == 0 ? 0 : weeklyCompleted / weeklyPossible;

  int get weeklyPercent => (weeklyProgress * 100).round();

  List<Habit> habitsInPeriod(HabitPeriod period) =>
      _habits.where((habit) => habit.period == period).toList(growable: false);

  DaySummary summaryFor(DateTime day) {
    final normalized = dateOnly(day);
    final active = _habits
        .where((habit) => !habit.createdAt.isAfter(normalized))
        .toList(growable: false);
    final completed =
        active.where((habit) => habit.isCompletedOn(normalized)).length;
    return DaySummary(completed: completed, total: active.length);
  }

  int completedInLastSevenDays(Habit habit) => lastSevenDays
      .where((day) => !habit.createdAt.isAfter(day) && habit.isCompletedOn(day))
      .length;

  int currentStreak(Habit habit) {
    var cursor = _today;
    if (!habit.isCompletedOn(cursor)) {
      cursor = addCalendarDays(cursor, -1);
    }
    var streak = 0;
    while (!cursor.isBefore(habit.createdAt) && habit.isCompletedOn(cursor)) {
      streak += 1;
      cursor = addCalendarDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    var best = 0;
    var running = 0;
    var cursor = habit.createdAt;
    while (!cursor.isAfter(_today)) {
      if (habit.isCompletedOn(cursor)) {
        running += 1;
        if (running > best) {
          best = running;
        }
      } else {
        running = 0;
      }
      cursor = addCalendarDays(cursor, 1);
    }
    return best;
  }

  void toggleToday(String id) => toggleOn(id, _today);

  void toggleOn(String id, DateTime day) {
    final target = dateOnly(day);
    if (target.isAfter(_today)) {
      return;
    }
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return;
    }
    final habit = _habits[index];
    if (target.isBefore(habit.createdAt)) {
      return;
    }
    final updatedKeys = Set<String>.of(habit.completedDateKeys);
    final key = dayKey(target);
    if (!updatedKeys.add(key)) {
      updatedKeys.remove(key);
    }
    _habits[index] = habit.copyWith(completedDateKeys: updatedKeys);
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required HabitIcon icon,
    required HabitAccent accent,
    required HabitPeriod period,
  }) {
    final habit = Habit(
      id: _nextIdLabel(),
      name: name.trim(),
      icon: icon,
      accent: accent,
      period: period,
      createdAt: _today,
      completedDateKeys: const <String>{},
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit? updateHabit({
    required String id,
    required String name,
    required HabitIcon icon,
    required HabitAccent accent,
    required HabitPeriod period,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final updated = _habits[index].copyWith(
      name: name.trim(),
      icon: icon,
      accent: accent,
      period: period,
    );
    _habits[index] = updated;
    notifyListeners();
    return updated;
  }

  RemovedHabit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return RemovedHabit(habit: removed, index: index);
  }

  void restoreHabit(RemovedHabit removed) {
    if (_habits.any((habit) => habit.id == removed.habit.id)) {
      return;
    }
    final index =
        removed.index > _habits.length ? _habits.length : removed.index;
    _habits.insert(index, removed.habit);
    notifyListeners();
  }

  String _nextIdLabel() {
    String id;
    do {
      id = 'habit-$_nextId';
      _nextId += 1;
    } while (_habits.any((habit) => habit.id == id));
    return id;
  }

  static List<Habit> _buildSampleHabits(DateTime today) {
    final start = addCalendarDays(today, -6);

    Habit sample({
      required String id,
      required String name,
      required HabitIcon icon,
      required HabitAccent accent,
      required HabitPeriod period,
      required List<int> completedDaysAgo,
    }) {
      return Habit(
        id: id,
        name: name,
        icon: icon,
        accent: accent,
        period: period,
        createdAt: start,
        completedDateKeys: completedDaysAgo
            .map((offset) => dayKey(addCalendarDays(today, -offset)))
            .toSet(),
      );
    }

    return <Habit>[
      sample(
        id: 'sample-water',
        name: 'Drink a glass of water',
        icon: HabitIcon.water,
        accent: HabitAccent.blue,
        period: HabitPeriod.morning,
        completedDaysAgo: const <int>[0, 1, 2, 3, 4, 5, 6],
      ),
      sample(
        id: 'sample-stretch',
        name: 'Stretch for 10 minutes',
        icon: HabitIcon.stretch,
        accent: HabitAccent.amber,
        period: HabitPeriod.morning,
        completedDaysAgo: const <int>[0, 1, 2, 4, 5],
      ),
      sample(
        id: 'sample-walk',
        name: 'Walk after lunch',
        icon: HabitIcon.walk,
        accent: HabitAccent.leaf,
        period: HabitPeriod.afternoon,
        completedDaysAgo: const <int>[0, 1, 3, 4, 6],
      ),
      sample(
        id: 'sample-read',
        name: 'Read 10 pages',
        icon: HabitIcon.read,
        accent: HabitAccent.violet,
        period: HabitPeriod.anytime,
        completedDaysAgo: const <int>[1, 2, 3, 5],
      ),
      sample(
        id: 'sample-phone',
        name: 'Phone away by 10',
        icon: HabitIcon.focus,
        accent: HabitAccent.rose,
        period: HabitPeriod.evening,
        completedDaysAgo: const <int>[2, 4, 5],
      ),
    ];
  }
}
