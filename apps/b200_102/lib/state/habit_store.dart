import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
    _activeDay = DateTime.now();
  }

  final List<Habit> _habits = <Habit>[];
  late DateTime _activeDay;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int get completed => _habits.where((Habit habit) => habit.doneToday).length;

  double get progress => _habits.isEmpty ? 0 : completed / total;

  bool get allDone => _habits.isNotEmpty && completed == total;

  void _seed() {
    _habits.addAll(<Habit>[
      Habit(
        id: 'water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        doneToday: true,
        streak: 5,
      ),
      Habit(
        id: 'move',
        name: 'Move for 30 minutes',
        emoji: '🏃',
        streak: 3,
      ),
      Habit(
        id: 'read',
        name: 'Read 10 pages',
        emoji: '📚',
        doneToday: true,
        streak: 12,
      ),
      Habit(
        id: 'meditate',
        name: 'Meditate for 5 minutes',
        emoji: '🧘',
      ),
      Habit(
        id: 'sleep',
        name: 'Lights out before 11pm',
        emoji: '😴',
        streak: 2,
      ),
    ]);
  }

  void addHabit(String name, String emoji) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: '${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
      ),
    );
    notifyListeners();
  }

  void toggleHabit(String id) {
    final Habit habit = _habits.firstWhere((Habit item) => item.id == id);
    habit.doneToday = !habit.doneToday;
    if (habit.doneToday) {
      habit.streak += 1;
    } else if (habit.streak > 0) {
      habit.streak -= 1;
    }
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    notifyListeners();
  }

  void resetToday() {
    for (final Habit habit in _habits) {
      habit.doneToday = false;
    }
    notifyListeners();
  }

  void syncDay() {
    final DateTime now = DateTime.now();
    if (now.year != _activeDay.year ||
        now.month != _activeDay.month ||
        now.day != _activeDay.day) {
      _activeDay = now;
      for (final Habit habit in _habits) {
        habit.doneToday = false;
      }
      notifyListeners();
    }
  }
}
