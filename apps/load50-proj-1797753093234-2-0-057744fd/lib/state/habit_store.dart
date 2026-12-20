import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _add('Drink water', '💧', 0);
    _add('Move for 20 minutes', '🏃', 1);
    _add('Read 10 pages', '📚', 2);
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  static DateTime dayOnly(DateTime day) =>
      DateTime(day.year, day.month, day.day);

  static String dayKey(DateTime day) {
    final d = dayOnly(day);
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';
  }

  void _add(String name, String emoji, int colorIndex) {
    final id = 'habit_${_nextId++}';
    _habits.add(
      Habit(id: id, name: name, emoji: emoji, colorIndex: colorIndex),
    );
    _completions[id] = <String>{};
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorIndex,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _add(trimmed, emoji, colorIndex);
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    _completions.remove(id);
    notifyListeners();
  }

  bool isDone(String id, DateTime day) {
    return _completions[id]?.contains(dayKey(day)) ?? false;
  }

  void toggle(String id, DateTime day) {
    final doneDays = _completions[id];
    if (doneDays == null) {
      return;
    }
    final key = dayKey(day);
    if (!doneDays.add(key)) {
      doneDays.remove(key);
    }
    notifyListeners();
  }

  int doneCount(DateTime day) {
    return _habits.where((habit) => isDone(habit.id, day)).length;
  }

  double progress(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  int streak(String id, DateTime today) {
    final doneDays = _completions[id];
    if (doneDays == null || doneDays.isEmpty) {
      return 0;
    }
    var cursor = dayOnly(today);
    if (!doneDays.contains(dayKey(cursor))) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (doneDays.contains(dayKey(cursor))) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreak(DateTime today) {
    var best = 0;
    for (final habit in _habits) {
      final value = streak(habit.id, today);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }
}
