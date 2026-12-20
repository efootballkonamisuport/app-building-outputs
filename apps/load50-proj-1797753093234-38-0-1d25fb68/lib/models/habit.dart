import '../core/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dayKey(date));

  void toggle(DateTime date) {
    final key = dayKey(date);
    if (!completedDates.add(key)) {
      completedDates.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var day = dateOnly(today);
    if (!isCompletedOn(day)) {
      day = addDays(day, -1);
    }
    var streak = 0;
    while (isCompletedOn(day)) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int get totalCheckIns => completedDates.length;
}
