import 'package:flutter/material.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now, List<Habit>? habits})
      : _habits = habits ?? _seedHabits(now ?? DateTime.now());

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalCheckIns => _habits.fold<int>(
        0,
        (int total, Habit habit) => total + habit.totalCheckIns,
      );

  int completedOn(DateTime date) =>
      _habits.where((Habit habit) => habit.isCompletedOn(date)).length;

  double completionFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(date) / _habits.length;
  }

  double get weekCompletion {
    if (_habits.isEmpty) {
      return 0;
    }
    final List<DateTime> days = lastSevenDays();
    final double total = days.fold<double>(
      0,
      (double sum, DateTime day) => sum + completionFor(day),
    );
    return total / days.length;
  }

  bool isCompleted(Habit habit, DateTime date) => habit.isCompletedOn(date);

  void toggle(Habit habit, DateTime date) {
    habit.setCompletedOn(date, !habit.isCompletedOn(date));
    notifyListeners();
  }

  void addHabit({required String name, required IconData icon}) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        icon: icon,
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final Habit removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  static List<Habit> _seedHabits(DateTime now) {
    final DateTime today = dateOnly(now);

    Set<String> days(Iterable<int> offsets) => offsets
        .map((int offset) => dayKey(today.subtract(Duration(days: offset))))
        .toSet();

    return <Habit>[
      Habit(
        id: 'drink-water',
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        completedDays: days(<int>[0, 1, 2, 4, 5, 6]),
      ),
      Habit(
        id: 'read-pages',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        completedDays: days(<int>[1, 2, 4, 5, 6]),
      ),
      Habit(
        id: 'walk',
        name: 'Walk for 20 minutes',
        icon: Icons.directions_walk_outlined,
        completedDays: days(<int>[0, 2, 3, 5]),
      ),
      Habit(
        id: 'stretch',
        name: 'Stretch before bed',
        icon: Icons.self_improvement_outlined,
        completedDays: days(<int>[1, 3, 6]),
      ),
    ];
  }
}
