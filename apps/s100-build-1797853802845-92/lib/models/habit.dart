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

  bool isDoneOn(DateTime day) => completedDays.contains(dayKey(day));

  bool toggle(DateTime day) {
    final key = dayKey(day);
    if (completedDays.remove(key)) return false;
    completedDays.add(key);
    return true;
  }
}
