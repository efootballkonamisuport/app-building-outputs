import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore();

  factory HabitStore.seeded() {
    final store = HabitStore();
    final now = DateTime.now();
    DateTime ago(int days) => DateTime(now.year, now.month, now.day - days);

    final habits = <Habit>[
      Habit(
        id: 'seed_0',
        name: 'Drink water',
        icon: Icons.water_drop_rounded,
        color: const Color(0xFF00639B),
      ),
      Habit(
        id: 'seed_1',
        name: 'Read 10 pages',
        icon: Icons.menu_book_rounded,
        color: const Color(0xFF6750A4),
      ),
      Habit(
        id: 'seed_2',
        name: 'Meditate',
        icon: Icons.self_improvement_rounded,
        color: const Color(0xFF006A60),
      ),
      Habit(
        id: 'seed_3',
        name: 'Evening walk',
        icon: Icons.directions_walk_rounded,
        color: const Color(0xFF8B5000),
      ),
    ];

    for (var i = 0; i < 5; i++) {
      habits[0].markCompleted(ago(i));
    }
    for (var i = 1; i <= 3; i++) {
      habits[1].markCompleted(ago(i));
    }
    for (var i = 0; i < 2; i++) {
      habits[2].markCompleted(ago(i));
    }
    habits[3].markCompleted(ago(3));

    store._habits.addAll(habits);
    store._nextId = habits.length;
    return store;
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  DateTime get today => Habit.dayKey(DateTime.now());

  void toggleHabit(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    _habits.add(
      Habit(id: 'habit_${_nextId++}', name: name, icon: icon, color: color),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isCompletedOn(day)).length;

  double completionOn(DateTime day) {
    if (_habits.isEmpty) return 0;
    return completedOn(day) / _habits.length;
  }

  int get completedToday => completedOn(today);

  double get todayProgress => completionOn(today);

  /// Completion ratios for the last seven days, oldest first.
  List<double> weeklySeries(DateTime reference) {
    final day = Habit.dayKey(reference);
    return List<double>.generate(7, (index) {
      final date = DateTime(day.year, day.month, day.day - (6 - index));
      return completionOn(date);
    });
  }

  double weeklyCompletion(DateTime reference) {
    if (_habits.isEmpty) return 0;
    final day = Habit.dayKey(reference);
    final start = DateTime(day.year, day.month, day.day - 6);
    var done = 0;
    for (final habit in _habits) {
      done += habit.completionsInRange(start, day);
    }
    return done / (_habits.length * 7);
  }

  int get weeklyCheckIns {
    final day = today;
    final start = DateTime(day.year, day.month, day.day - 6);
    var done = 0;
    for (final habit in _habits) {
      done += habit.completionsInRange(start, day);
    }
    return done;
  }

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCompletions);

  Habit? get bestStreakHabit {
    if (_habits.isEmpty) return null;
    Habit? best;
    var bestValue = 0;
    for (final habit in _habits) {
      final value = habit.currentStreak(today);
      if (value > bestValue) {
        best = habit;
        bestValue = value;
      }
    }
    return best;
  }

  int get bestStreak =>
      _habits.fold<int>(0, (best, habit) {
        final value = habit.currentStreak(today);
        return value > best ? value : best;
      });
}
