import 'date_utils.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorIndex,
    Set<String>? completed,
  }) : completed = completed ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int colorIndex;
  final Set<String> completed;

  bool isDone(DateTime date) => completed.contains(dateKey(date));

  void toggle(DateTime date) {
    final String key = dateKey(date);
    if (!completed.remove(key)) {
      completed.add(key);
    }
  }

  int currentStreak(DateTime today) {
    DateTime day = dateOnly(today);
    if (!isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (isDone(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
