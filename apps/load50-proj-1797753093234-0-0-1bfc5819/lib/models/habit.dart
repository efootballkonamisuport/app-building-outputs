import 'package:flutter/material.dart';

/// A single habit and the days it has been completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    required this.createdAt,
    Set<String>? completions,
  }) : completedDays = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  Color color;
  final DateTime createdAt;
  final Set<String> completedDays;

  static String dayKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int get totalCheckIns => completedDays.length;

  int currentStreak([DateTime? now]) {
    final today = DateUtils.dateOnly(now ?? DateTime.now());
    var cursor =
        isCompletedOn(today) ? today : today.subtract(const Duration(days: 1));
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get bestStreak {
    if (completedDays.isEmpty) return 0;
    final dates = completedDays.map(DateTime.parse).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < dates.length; i++) {
      final gap = DateUtils.dateOnly(dates[i])
          .difference(DateUtils.dateOnly(dates[i - 1]))
          .inDays;
      if (gap == 1) {
        run++;
        if (run > best) best = run;
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }
}
