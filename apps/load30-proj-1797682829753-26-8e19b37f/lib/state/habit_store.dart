import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  void _seed() {
    final start = dayOnly(DateTime.now());
    _habits.addAll(<Habit>[
      Habit(
        id: 'habit-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        colorValue: 0xFF2E7D5B,
      ),
      Habit(
        id: 'habit-read',
        name: 'Read for 20 minutes',
        emoji: '📖',
        colorValue: 0xFF3A6EA5,
      ),
      Habit(
        id: 'habit-walk',
        name: 'Take a morning walk',
        emoji: '🚶',
        colorValue: 0xFFC25B3F,
      ),
      Habit(
        id: 'habit-meditate',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
        colorValue: 0xFF8E5CC7,
      ),
    ]);

    for (var i = 0; i < _habits.length; i++) {
      for (var back = 1; back <= 6; back++) {
        if ((i + back) % 3 != 0) {
          _habits[i].completedDates.add(
            dateKey(start.subtract(Duration(days: back))),
          );
        }
      }
    }
    _habits[0].completedDates.add(dateKey(start));
    _habits[2].completedDates.add(dateKey(start));
  }

  int completedCountOn(DateTime date) =>
      _habits.where((habit) => habit.isCompletedOn(date)).length;

  double completionRateOn(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedCountOn(date) / _habits.length;
  }

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.completedDates.length);

  int get bestStreak {
    var best = 0;
    final now = DateTime.now();
    for (final habit in _habits) {
      final streak = habit.streakOn(now);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  Habit? get bestHabit {
    Habit? best;
    var bestValue = 0;
    final now = DateTime.now();
    for (final habit in _habits) {
      final streak = habit.streakOn(now);
      if (streak > bestValue) {
        bestValue = streak;
        best = habit;
      }
    }
    return best;
  }

  double get weeklyRate {
    final start = dayOnly(DateTime.now());
    var total = 0.0;
    for (var back = 0; back < 7; back++) {
      total += completionRateOn(start.subtract(Duration(days: back)));
    }
    return total / 7;
  }

  void toggleHabit(String id, DateTime date) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: name,
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String id, {
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    for (final habit in _habits) {
      if (habit.id == id) {
        habit
          ..name = name
          ..emoji = emoji
          ..colorValue = colorValue;
        notifyListeners();
        return;
      }
    }
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }
}
