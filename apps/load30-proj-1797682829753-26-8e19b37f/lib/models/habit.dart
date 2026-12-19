import '../utils/dates.dart';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Set<String>? completedDates,
  }) : completedDates = completedDates ?? <String>{};

  final String id;
  String name;
  String emoji;
  int colorValue;
  final Set<String> completedDates;

  bool isCompletedOn(DateTime date) => completedDates.contains(dateKey(date));

  bool toggle(DateTime date) {
    final key = dateKey(date);
    if (completedDates.contains(key)) {
      completedDates.remove(key);
      return false;
    }
    completedDates.add(key);
    return true;
  }

  int streakOn(DateTime reference) {
    var day = dayOnly(reference);
    if (!isCompletedOn(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isCompletedOn(day)) {
      count++;
      day = day.subtract(const Duration(days: 1));
    }
    return count;
  }
}
