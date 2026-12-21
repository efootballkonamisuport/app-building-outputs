import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  String name;
  String emoji;
  final Set<String> completedDays;

  bool isDone(DateTime date) => completedDays.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  void markDone(DateTime date) => completedDays.add(dayKey(date));

  int streak(DateTime now) {
    final today = startOfDay(now);
    var cursor = isDone(today)
        ? today
        : today.subtract(const Duration(days: 1));
    var count = 0;
    while (isDone(cursor)) {
      count++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get totalCheckIns => completedDays.length;
}
