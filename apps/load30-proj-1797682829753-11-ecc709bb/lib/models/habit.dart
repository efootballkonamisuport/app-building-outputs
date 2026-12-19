/// A single habit and the days it has been completed.
class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDays,
  }) : _completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorValue;
  final Set<String> _completedDays;

  Set<String> get completedDays => Set<String>.unmodifiable(_completedDays);

  int get totalCheckIns => _completedDays.length;

  static String dayKey(DateTime day) {
    final year = day.year.toString().padLeft(4, '0');
    final month = day.month.toString().padLeft(2, '0');
    final date = day.day.toString().padLeft(2, '0');
    return '$year-$month-$date';
  }

  bool isCompletedOn(DateTime day) => _completedDays.contains(dayKey(day));

  void setCompletedOn(DateTime day, bool completed) {
    final key = dayKey(day);
    if (completed) {
      _completedDays.add(key);
    } else {
      _completedDays.remove(key);
    }
  }

  /// Consecutive completed days ending today, or yesterday when today is
  /// still open. This keeps a streak alive until the day is missed.
  int streak(DateTime today) {
    var cursor = DateTime(today.year, today.month, today.day);
    if (!isCompletedOn(cursor)) {
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    var count = 0;
    while (isCompletedOn(cursor)) {
      count += 1;
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return count;
  }
}
