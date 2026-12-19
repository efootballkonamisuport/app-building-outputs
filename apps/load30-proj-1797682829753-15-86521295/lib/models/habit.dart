import 'package:flutter/material.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final IconData icon;
  final Color color;
  final Set<String> completedDates;

  static String dayKey(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  bool isCompletedOn(DateTime date) => completedDates.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  int get totalCompletions => completedDates.length;

  int currentStreak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
      if (!isCompletedOn(cursor)) {
        return 0;
      }
    }
    var streak = 0;
    while (isCompletedOn(cursor)) {
      streak++;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int completionsInLastDays(int days, DateTime today) {
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isCompletedOn(DateTime(today.year, today.month, today.day - i))) {
        count++;
      }
    }
    return count;
  }
}
