import 'package:flutter/material.dart';

import '../models/habit.dart';

/// In-memory source of truth for habits and their daily completions.
class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) {
    if (seed) {
      _seedSamples();
    }
  }

  final List<Habit> _habits = <Habit>[];
  final DateTime _today = dateOnly(DateTime.now());
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => _today;

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get progress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  String get message {
    if (_habits.isEmpty) {
      return 'Add a habit to start building your streak.';
    }
    if (completedToday == 0) {
      return 'A fresh day — check one off to begin.';
    }
    if (completedToday == total) {
      return 'All done — great work today!';
    }
    return 'Keep going — ${total - completedToday} left for today.';
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _idCounter++;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-$_idCounter',
        name: trimmed,
        emoji: emoji,
        color: color,
      ),
    );
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((existing) => existing.id == habit.id)) {
      return;
    }
    _habits.add(habit);
    notifyListeners();
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  void _seedSamples() {
    final water = Habit(
      id: 'sample-water',
      name: 'Drink 8 glasses of water',
      emoji: '💧',
      color: const Color(0xFF1E88E5),
    )..completedDates.addAll(<String>{
        dateKey(daysAgo(_today, 1)),
        dateKey(daysAgo(_today, 2)),
        dateKey(daysAgo(_today, 3)),
      });

    final run = Habit(
      id: 'sample-run',
      name: 'Morning run',
      emoji: '🏃',
      color: const Color(0xFFFB8C00),
    )..completedDates.addAll(<String>{
        dateKey(daysAgo(_today, 1)),
        dateKey(daysAgo(_today, 4)),
      });

    final read = Habit(
      id: 'sample-read',
      name: 'Read 20 pages',
      emoji: '📚',
      color: const Color(0xFF8E24AA),
    )..completedDates.add(dateKey(daysAgo(_today, 2)));

    _habits.addAll(<Habit>[water, run, read]);
  }
}
