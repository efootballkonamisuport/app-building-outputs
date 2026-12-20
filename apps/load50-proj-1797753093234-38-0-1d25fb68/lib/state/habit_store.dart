import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../core/dates.dart';
import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.done,
    required this.total,
  });

  final DateTime date;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore._({required DateTime today, required List<Habit> habits})
      : _today = today,
        _habits = habits;

  factory HabitStore.seeded({DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final habits = <Habit>[
      Habit(
        id: 'water',
        name: 'Drink water',
        emoji: '💧',
        completedDates: {
          dayKey(addDays(today, -2)),
          dayKey(addDays(today, -1)),
          dayKey(today),
        },
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        emoji: '📖',
        completedDates: {
          dayKey(addDays(today, -3)),
          dayKey(addDays(today, -2)),
          dayKey(addDays(today, -1)),
        },
      ),
      Habit(
        id: 'walk',
        name: 'Walk 20 minutes',
        emoji: '🚶',
        completedDates: {
          dayKey(addDays(today, -1)),
          dayKey(today),
        },
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate 5 minutes',
        emoji: '🧘',
        completedDates: <String>{},
      ),
    ];
    return HabitStore._(today: today, habits: habits);
  }

  final DateTime _today;
  final List<Habit> _habits;
  int _nextId = 0;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get activeHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get todayRatio =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCheckIns);

  int get bestStreak => _habits.fold<int>(
        0,
        (best, habit) => math.max(best, habit.currentStreak(_today)),
      );

  int get perfectDays {
    if (_habits.isEmpty) {
      return 0;
    }
    var count = 0;
    for (var offset = 0; offset < 30; offset++) {
      final day = addDays(_today, -offset);
      final done =
          _habits.where((habit) => habit.isCompletedOn(day)).length;
      if (done == _habits.length) {
        count++;
      }
    }
    return count;
  }

  List<DayProgress> get lastSevenDays {
    return List<DayProgress>.generate(7, (index) {
      final day = addDays(_today, index - 6);
      return DayProgress(
        date: day,
        done: _habits.where((habit) => habit.isCompletedOn(day)).length,
        total: _habits.length,
      );
    });
  }

  void toggle(Habit habit) {
    if (!_habits.contains(habit)) {
      return;
    }
    habit.toggle(_today);
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    _nextId++;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-$_nextId',
        name: name,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }
}
