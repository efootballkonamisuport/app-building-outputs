String dateKey(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    DateTime? createdAt,
    Set<String>? completions,
  })  : createdAt = createdAt ?? dayOnly(DateTime.now()),
        completions = completions ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorIndex;
  final DateTime createdAt;
  final Set<String> completions;

  bool isDone(DateTime day) => completions.contains(dateKey(day));

  bool get isDoneToday => isDone(DateTime.now());

  void toggle(DateTime day) {
    final String key = dateKey(day);
    if (!completions.remove(key)) {
      completions.add(key);
    }
  }

  int currentStreak(DateTime now) {
    DateTime cursor = dayOnly(now);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int streak = 0;
    while (isDone(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int completionsInRange(DateTime start, int days) {
    int count = 0;
    for (int i = 0; i < days; i += 1) {
      if (isDone(start.add(Duration(days: i)))) count += 1;
    }
    return count;
  }
}
