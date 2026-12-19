import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  static const List<Color> palette = <Color>[
    Color(0xFF2E7D5B),
    Color(0xFF3D5AFE),
    Color(0xFFB26A00),
    Color(0xFFC2185B),
    Color(0xFF7B4FBF),
    Color(0xFF00796B),
  ];

  DateTime get today {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day);
  }

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  int get totalToday => _habits.length;

  double get progressToday =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  bool get allDone => _habits.isNotEmpty && completedToday == _habits.length;

  int completedOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  void toggleToday(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit({required String name, required IconData icon}) {
    final color = palette[_habits.length % palette.length];
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: name,
        icon: icon,
        color: color,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void _seed() {
    final now = today;
    _habits.addAll(<Habit>[
      _seedHabit(
        name: 'Drink water',
        icon: Icons.water_drop_outlined,
        color: palette[0],
        today: now,
        daysAgo: const <int>[1, 2, 3, 4, 5, 6],
      ),
      _seedHabit(
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        color: palette[1],
        today: now,
        daysAgo: const <int>[1, 2, 4, 6],
      ),
      _seedHabit(
        name: 'Evening walk',
        icon: Icons.directions_walk,
        color: palette[2],
        today: now,
        daysAgo: const <int>[2, 3, 5],
      ),
    ]);
  }

  Habit _seedHabit({
    required String name,
    required IconData icon,
    required Color color,
    required DateTime today,
    required List<int> daysAgo,
  }) {
    final habit = Habit(
      id: '${name.toLowerCase().replaceAll(' ', '-')}-seed',
      name: name,
      icon: icon,
      color: color,
    );
    for (final offset in daysAgo) {
      habit.completedDates.add(
        Habit.dayKey(DateTime(today.year, today.month, today.day - offset)),
      );
    }
    return habit;
  }
}
