import '../utils/dates.dart';

class DayMark {
  const DayMark({
    required this.date,
    required this.scheduled,
    required this.completed,
    required this.isToday,
  });

  final DateTime date;
  final bool scheduled;
  final bool completed;
  final bool isToday;
}

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.colorValue,
    required this.weekdays,
    required this.createdAt,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  final String title;
  final String emoji;
  final int colorValue;
  final Set<int> weekdays;
  final DateTime createdAt;
  final Set<String> completions;

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  bool isCompletedOn(DateTime date) => completions.contains(dayKey(date));

  int currentStreak(DateTime today) {
    final DateTime todayOnly = dateOnly(today);
    DateTime cursor = todayOnly;
    int count = 0;
    bool passedToday = false;

    for (int i = 0; i < 3660; i++) {
      if (isScheduledOn(cursor)) {
        if (isCompletedOn(cursor)) {
          count++;
          passedToday = true;
        } else if (!passedToday && dayKey(cursor) == dayKey(todayOnly)) {
          passedToday = true;
        } else {
          break;
        }
      }
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  int bestStreak(DateTime today) {
    DateTime cursor = dateOnly(createdAt);
    final DateTime end = dateOnly(today);
    int run = 0;
    int best = 0;
    int guard = 0;

    while (!cursor.isAfter(end) && guard < 3660) {
      if (isScheduledOn(cursor)) {
        if (isCompletedOn(cursor)) {
          run++;
          if (run > best) {
            best = run;
          }
        } else {
          run = 0;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
      guard++;
    }
    return best;
  }

  List<DayMark> weekMarks(DateTime today) {
    final DateTime monday = startOfWeek(today);
    final String todayKey = dayKey(today);
    return List<DayMark>.generate(7, (int index) {
      final DateTime date = monday.add(Duration(days: index));
      return DayMark(
        date: date,
        scheduled: isScheduledOn(date),
        completed: isCompletedOn(date),
        isToday: dayKey(date) == todayKey,
      );
    });
  }

  Habit copyWith({
    String? title,
    String? emoji,
    int? colorValue,
    Set<int>? weekdays,
    Set<String>? completions,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      colorValue: colorValue ?? this.colorValue,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
      completions: completions ?? Set<String>.of(this.completions),
    );
  }
}
