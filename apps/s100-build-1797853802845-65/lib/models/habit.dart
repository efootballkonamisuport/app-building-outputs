class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completions,
    DateTime? createdAt,
  }) : _completions = completions ?? <String>{},
       createdAt = createdAt ?? DateTime.now();

  final String id;
  String name;
  String emoji;
  final DateTime createdAt;
  final Set<String> _completions;

  static DateTime _dateOnly(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  static String dateKey(DateTime date) {
    final d = _dateOnly(date);
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }

  bool isDoneOn(DateTime date) => _completions.contains(dateKey(date));

  void setDoneOn(DateTime date, bool done) {
    final key = dateKey(date);
    if (done) {
      _completions.add(key);
    } else {
      _completions.remove(key);
    }
  }

  int get totalCompletions => _completions.length;

  int completionsInLastDays(int days, {DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    var count = 0;
    for (var i = 0; i < days; i++) {
      if (isDoneOn(today.subtract(Duration(days: i)))) {
        count += 1;
      }
    }
    return count;
  }

  int currentStreak({DateTime? now}) {
    final today = _dateOnly(now ?? DateTime.now());
    var cursor = today;
    if (!isDoneOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDoneOn(cursor)) {
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
      if (streak > 3650) {
        break;
      }
    }
    return streak;
  }
}
