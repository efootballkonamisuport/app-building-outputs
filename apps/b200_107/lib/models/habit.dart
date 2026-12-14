import 'package:flutter/material.dart';

/// Returns a stable `yyyy-MM-dd` key for a calendar day.
String dateKey(DateTime day) {
  final year = day.year.toString().padLeft(4, '0');
  final month = day.month.toString().padLeft(2, '0');
  final date = day.day.toString().padLeft(2, '0');
  return '$year-$month-$date';
}

/// Strips the time component so dates compare cleanly.
DateTime dateOnly(DateTime day) => DateTime(day.year, day.month, day.day);

/// Returns [days] before [day], staying on the calendar boundary.
DateTime daysAgo(DateTime day, int days) =>
    DateTime(day.year, day.month, day.day - days);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.color,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Color color;

  /// Set of completed days stored as `yyyy-MM-dd` keys.
  final Set<String> completedDates;

  bool isCompletedOn(DateTime day) => completedDates.contains(dateKey(day));

  void toggle(DateTime day) {
    final key = dateKey(day);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  /// Consecutive completed days ending today (or yesterday if today is open).
  int streak(DateTime today) {
    var day = dateOnly(today);
    if (!isCompletedOn(day)) {
      day = daysAgo(day, 1);
    }
    var count = 0;
    while (isCompletedOn(day)) {
      count++;
      day = daysAgo(day, 1);
    }
    return count;
  }
}
