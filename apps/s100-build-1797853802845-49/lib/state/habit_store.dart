import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? seedDate}) {
    _seed(seedDate ?? DateTime.now());
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get isEmpty => _habits.isEmpty;

  Habit? findById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit({
    required String id,
    required String name,
    required String emoji,
  }) {
    final habit = findById(id);
    if (habit == null) {
      return;
    }
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void toggle(Habit habit, DateTime date) {
    habit.toggle(date);
    notifyListeners();
  }

  void markAllDone(DateTime date) {
    for (final habit in _habits) {
      habit.markDone(date);
    }
    notifyListeners();
  }

  int completedCount(DateTime date) {
    return _habits.where((habit) => habit.isDone(date)).length;
  }

  double completionRatio(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCount(date) / _habits.length;
  }

  int checkInsBetween(DateTime start, DateTime end) {
    final first = startOfDay(start);
    final last = startOfDay(end);
    var total = 0;
    for (final habit in _habits) {
      for (final key in habit.completedDays) {
        final parts = key.split('-');
        final date = DateTime(
          int.parse(parts[0]),
          int.parse(parts[1]),
          int.parse(parts[2]),
        );
        if (!date.isBefore(first) && !date.isAfter(last)) {
          total++;
        }
      }
    }
    return total;
  }

  int bestStreak(DateTime now) {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak(now);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  void _seed(DateTime now) {
    final today = startOfDay(now);
    const seeds = <List<String>>[
      <String>['Drink water', '💧'],
      <String>['Walk outside', '🌿'],
      <String>['Read 10 pages', '📖'],
      <String>['Stretch for 5 minutes', '🧘'],
    ];
    for (var index = 0; index < seeds.length; index++) {
      final habit = Habit(
        id: 'habit-${_nextId++}',
        name: seeds[index][0],
        emoji: seeds[index][1],
      );
      for (var offset = 1; offset <= 6; offset++) {
        if ((index + offset) % 3 != 0) {
          habit.markDone(today.subtract(Duration(days: offset)));
        }
      }
      _habits.add(habit);
    }
  }
}
