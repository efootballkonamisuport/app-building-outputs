import '../date_helpers.dart';

class HabitDraft {
  const HabitDraft({
    required this.name,
    required this.emoji,
    required this.colorValue,
  });

  final String name;
  final String emoji;
  final int colorValue;
}

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.colorValue,
    Iterable<DateTime> completedDates = const [],
  }) {
    for (final date in completedDates) {
      completed.add(dayKey(date));
    }
  }

  final String id;
  String name;
  String emoji;
  int colorValue;
  final Set<String> completed = <String>{};

  bool isDoneOn(DateTime date) => completed.contains(dayKey(date));
}
