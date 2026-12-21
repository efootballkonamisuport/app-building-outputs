/// Strips the time component from [date].
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Stable key for a calendar day, used in completion sets.
String dayKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Adds [days] calendar days without daylight-saving drift.
DateTime addDays(DateTime date, int days) =>
    DateTime(date.year, date.month, date.day + days);

/// A single habit and the days it was completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    required this.createdAt,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final DateTime createdAt;
  final Set<String> completedDays;

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  bool get isDoneToday => isDoneOn(DateTime.now());

  /// Consecutive completed days ending today (or yesterday when today is
  /// still open).
  int currentStreak([DateTime? from]) {
    var day = dateOnly(from ?? DateTime.now());
    if (!isDoneOn(day)) {
      day = addDays(day, -1);
    }
    var count = 0;
    while (isDoneOn(day)) {
      count++;
      day = addDays(day, -1);
    }
    return count;
  }

  /// Number of completed days in the window ending [from] (inclusive).
  int completionsInLastDays(int days, [DateTime? from]) {
    final end = dateOnly(from ?? DateTime.now());
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(addDays(end, -i))) count++;
    }
    return count;
  }
}

/// Completion summary for one calendar day.
class DayStat {
  const DayStat({required this.date, required this.done, required this.total});

  final DateTime date;
  final int done;
  final int total;

  double get rate => total == 0 ? 0 : done / total;
}
