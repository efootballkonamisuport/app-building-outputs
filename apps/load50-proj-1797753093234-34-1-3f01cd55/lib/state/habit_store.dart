import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/habit.dart';

/// In-memory source of truth for the daily checklist.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
    _loadingTimer = Timer(const Duration(milliseconds: 550), () {
      _isLoading = false;
      notifyListeners();
    });
  }

  final List<Habit> _habits = <Habit>[];
  Timer? _loadingTimer;
  bool _isLoading = true;

  bool get isLoading => _isLoading;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => DateUtils.dateOnly(DateTime.now());

  int get doneToday => _habits.where((h) => h.isDoneOn(today)).length;

  double get todayFraction => _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get totalCompletions =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  int get bestStreak => _habits.fold(
        0,
        (best, habit) => math.max(best, habit.currentStreak(today)),
      );

  int completionsOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  double fractionOn(DateTime day) =>
      _habits.isEmpty ? 0 : completionsOn(day) / _habits.length;

  void toggle(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit(String name, IconData icon) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        icon: icon,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void _seed() {
    final now = DateTime.now();
    final start = DateUtils.dateOnly(now);
    DateTime ago(int days) => start.subtract(Duration(days: days));

    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        icon: Icons.water_drop_outlined,
        history: <DateTime>[ago(0), ago(1), ago(2), ago(4), ago(5), ago(6)],
      ),
      Habit(
        id: 'walk',
        name: 'Take a morning walk',
        icon: Icons.directions_walk,
        history: <DateTime>[ago(1), ago(2), ago(3), ago(5)],
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        history: <DateTime>[ago(0), ago(2), ago(3), ago(4), ago(6)],
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 5 minutes',
        icon: Icons.self_improvement,
        history: <DateTime>[ago(1), ago(3), ago(4), ago(5), ago(6)],
      ),
    ]);
  }

  @override
  void dispose() {
    _loadingTimer?.cancel();
    super.dispose();
  }
}
