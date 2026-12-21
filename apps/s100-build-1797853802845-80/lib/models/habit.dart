import 'package:flutter/material.dart';

import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.icon,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  IconData icon;
  final Set<String> completedDays;

  bool isCompletedOn(DateTime date) => completedDays.contains(dayKey(date));

  void setCompletedOn(DateTime date, bool completed) {
    final String key = dayKey(date);
    if (completed) {
      completedDays.add(key);
    } else {
      completedDays.remove(key);
    }
  }

  int get totalCheckIns => completedDays.length;

  int streak([DateTime? now]) {
    DateTime cursor = dateOnly(now ?? DateTime.now());
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (isCompletedOn(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int checkInsInLastDays(int days, [DateTime? now]) {
    final DateTime end = dateOnly(now ?? DateTime.now());
    int count = 0;
    for (int i = 0; i < days; i++) {
      if (isCompletedOn(end.subtract(Duration(days: i)))) {
        count++;
      }
    }
    return count;
  }
}
