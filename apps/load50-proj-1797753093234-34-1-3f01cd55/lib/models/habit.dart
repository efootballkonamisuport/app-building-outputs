import 'package:flutter/material.dart';

/// A single habit and the days it was completed on.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Iterable<DateTime> history = const <DateTime>[],
  }) {
    for (final day in history) {
      _completed.add(DateUtils.dateOnly(day));
    }
  }

  final String id;
  final String name;
  final IconData icon;
  final Set<DateTime> _completed = <DateTime>{};

  bool isDoneOn(DateTime day) => _completed.contains(DateUtils.dateOnly(day));

  /// Flips completion for [day] and reports the new state.
  bool toggle(DateTime day) {
    final normalized = DateUtils.dateOnly(day);
    if (_completed.remove(normalized)) {
      return false;
    }
    _completed.add(normalized);
    return true;
  }

  int get totalCompletions => _completed.length;

  int completionsInLast(DateTime today, int days) {
    var count = 0;
    final start = DateUtils.dateOnly(today);
    for (var i = 0; i < days; i++) {
      if (isDoneOn(start.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }

  /// Consecutive days ending today (or yesterday, while today is still open).
  int currentStreak(DateTime today) {
    var day = DateUtils.dateOnly(today);
    if (!isDoneOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(day)) {
      streak++;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
