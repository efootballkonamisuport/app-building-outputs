import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore._();

  factory HabitStore.seeded() {
    final store = HabitStore._();
    store._seed();
    return store;
  }

  final List<Habit> _habits = [];

  List<Habit> get habits => List.unmodifiable(_habits);

  int get total => _habits.length;

  static String dateKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year.toString().padLeft(4, '0')}-$month-$day';
  }

  bool isDone(Habit habit, [DateTime? date]) {
    return habit.completedDays.contains(dateKey(date ?? DateTime.now()));
  }

  void toggle(Habit habit, [DateTime? date]) {
    final key = dateKey(date ?? DateTime.now());
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  int doneCount([DateTime? date]) {
    return _habits.where((habit) => isDone(habit, date)).length;
  }

  double completion([DateTime? date]) {
    if (_habits.isEmpty) return 0;
    return doneCount(date) / _habits.length;
  }

  int completedOn(DateTime date) {
    return _habits.where((habit) => isDone(habit, date)).length;
  }

  double completionOn(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedOn(date) / _habits.length;
  }

  int weeklyDone(Habit habit, [DateTime? now]) {
    return lastSevenDays(now).where((day) => isDone(habit, day)).length;
  }

  int currentStreak(Habit habit, [DateTime? now]) {
    var day = DateUtils.dateOnly(now ?? DateTime.now());
    if (!isDone(habit, day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(habit, day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DateTime> lastSevenDays([DateTime? now]) {
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    return List.generate(
      7,
      (index) => today.subtract(Duration(days: 6 - index)),
    );
  }

  double weeklyCompletion([DateTime? now]) {
    if (_habits.isEmpty) return 0;
    final days = lastSevenDays(now);
    final total = days.fold<int>(0, (sum, day) => sum + completedOn(day));
    return total / (_habits.length * days.length);
  }

  int perfectDays([DateTime? now]) {
    if (_habits.isEmpty) return 0;
    return lastSevenDays(now)
        .where((day) => completedOn(day) == _habits.length)
        .length;
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final now = DateTime.now();
    _habits.add(
      Habit(
        id: 'h${now.microsecondsSinceEpoch}',
        name: name.trim(),
        emoji: emoji,
        color: color,
        createdAt: now,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    Habit habit, {
    required String name,
    required String emoji,
    required Color color,
  }) {
    habit.name = name.trim();
    habit.emoji = emoji;
    habit.color = color;
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.removeWhere((item) => item.id == habit.id);
    notifyListeners();
  }

  void _seed() {
    final today = DateUtils.dateOnly(DateTime.now());
    final seeds = <({
      String name,
      String emoji,
      Color color,
      bool Function(int) pattern
    })>[
      (
        name: 'Morning stretch',
        emoji: '🧘',
        color: const Color(0xFF3A7D5C),
        pattern: (day) => day != 2,
      ),
      (
        name: 'Read 10 pages',
        emoji: '📚',
        color: const Color(0xFF4B6BB5),
        pattern: (day) => day % 3 != 0,
      ),
      (
        name: 'Drink water',
        emoji: '💧',
        color: const Color(0xFF2E8B9A),
        pattern: (day) => day != 4,
      ),
    ];

    for (var index = 0; index < seeds.length; index++) {
      final seed = seeds[index];
      final habit = Habit(
        id: 'seed$index',
        name: seed.name,
        emoji: seed.emoji,
        color: seed.color,
        createdAt: today.subtract(const Duration(days: 30)),
      );
      for (var day = 1; day <= 6; day++) {
        if (seed.pattern(day)) {
          habit.completedDays.add(
            dateKey(today.subtract(Duration(days: day))),
          );
        }
      }
      _habits.add(habit);
    }
  }
}
