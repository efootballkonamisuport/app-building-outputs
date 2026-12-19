import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
  });

  final String id;
  String name;
  IconData icon;
  Color color;
  final Set<DateTime> _completedDays = <DateTime>{};

  static DateTime dayKey(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  bool isCompletedOn(DateTime day) => _completedDays.contains(dayKey(day));

  /// Toggles completion for [day] and returns the new completed state.
  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (_completedDays.contains(key)) {
      _completedDays.remove(key);
      return false;
    }
    _completedDays.add(key);
    return true;
  }

  void markCompleted(DateTime day) => _completedDays.add(dayKey(day));

  int get totalCompletions => _completedDays.length;

  int completionsInRange(DateTime start, DateTime end) {
    final first = dayKey(start);
    final last = dayKey(end);
    var count = 0;
    for (final day in _completedDays) {
      if (!day.isBefore(first) && !day.isAfter(last)) count++;
    }
    return count;
  }

  /// Consecutive completed days ending today, or yesterday when today is
  /// still open.
  int currentStreak(DateTime today) {
    var cursor = dayKey(today);
    if (!_completedDays.contains(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
      if (!_completedDays.contains(cursor)) return 0;
    }
    var streak = 0;
    while (_completedDays.contains(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }
}
