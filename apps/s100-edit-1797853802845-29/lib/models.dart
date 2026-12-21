import 'package:flutter/material.dart';

const List<String> weekdayNames = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

DateTime addDays(DateTime value, int days) =>
    DateTime(value.year, value.month, value.day + days);

String dayKey(DateTime value) {
  final d = dateOnly(value);
  final y = d.year.toString().padLeft(4, '0');
  final m = d.month.toString().padLeft(2, '0');
  final day = d.day.toString().padLeft(2, '0');
  return '$y-$m-$day';
}

DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime.utc(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

String formatFullDate(DateTime value) {
  return '${weekdayNames[value.weekday - 1]}, ${value.day} ${monthNames[value.month - 1]}';
}

String weekdayInitial(DateTime value) {
  return weekdayNames[value.weekday - 1].substring(0, 1);
}

/// A single habit and the set of calendar days on which it was completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final Set<String> completedDays;

  Color get color => Color(colorValue);

  bool isDoneOn(DateTime date) => completedDays.contains(dayKey(date));

  /// Marks the habit as done or not done for [date].
  bool toggle(DateTime date) {
    final key = dayKey(date);
    if (completedDays.contains(key)) {
      completedDays.remove(key);
      return false;
    }
    completedDays.add(key);
    return true;
  }

  int currentStreak(DateTime today) {
    var cursor = dateOnly(today);
    if (!isDoneOn(cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak() {
    if (completedDays.isEmpty) return 0;
    final days = completedDays.map(parseDayKey).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = days[i].difference(days[i - 1]).inDays;
      if (gap == 1) {
        run++;
      } else if (gap != 0) {
        run = 1;
      }
      if (run > best) best = run;
    }
    return best;
  }

  /// Fraction of the [window] days ending at [today] that were completed.
  double completionRate(DateTime today, {int window = 7}) {
    var done = 0;
    final end = dateOnly(today);
    for (var i = 0; i < window; i++) {
      if (isDoneOn(addDays(end, -i))) done++;
    }
    return done / window;
  }
}
