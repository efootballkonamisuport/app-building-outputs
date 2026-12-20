import '../utils/date_utils.dart';

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.accentIndex,
    required Set<int> weekdays,
    required this.createdAt,
    Set<String> completions = const {},
  })  : weekdays = Set.unmodifiable(weekdays),
        completions = Set.unmodifiable(completions);

  final String id;
  final String title;
  final String emoji;
  final int accentIndex;
  final Set<int> weekdays;
  final DateTime createdAt;
  final Set<String> completions;

  bool isScheduledOn(DateTime date) => weekdays.contains(date.weekday);

  bool isCompletedOn(DateTime date) => completions.contains(dateKey(date));

  int get totalCompletions => completions.length;

  bool get isDaily => weekdays.length == DateTime.daysPerWeek;

  String get scheduleLabel {
    if (isDaily) return 'Every day';
    final sorted = weekdays.toList()..sort();
    if (sorted.length == 5 &&
        sorted
            .every((day) => day >= DateTime.monday && day <= DateTime.friday)) {
      return 'Weekdays';
    }
    if (sorted.length == 2 &&
        sorted.contains(DateTime.saturday) &&
        sorted.contains(DateTime.sunday)) {
      return 'Weekends';
    }
    return sorted.map(weekdayShort).join(', ');
  }

  int currentStreak(DateTime today) {
    final start = dateOnly(today);
    var day = start;
    var streak = 0;

    for (var guard = 0; guard < 3660; guard++) {
      if (isScheduledOn(day)) {
        if (isCompletedOn(day)) {
          streak++;
        } else if (!isSameDay(day, start)) {
          break;
        }
      }
      day = addDays(day, -1);
    }
    return streak;
  }

  int bestStreak(DateTime today) {
    if (completions.isEmpty) return 0;

    final end = dateOnly(today);
    var earliest = completions.map(parseDateKey).reduce(
          (a, b) => a.isBefore(b) ? a : b,
        );

    var day = earliest;
    var running = 0;
    var best = 0;

    for (var guard = 0; guard < 3660 && !day.isAfter(end); guard++) {
      if (isScheduledOn(day)) {
        if (isCompletedOn(day)) {
          running++;
          if (running > best) best = running;
        } else if (!isSameDay(day, end)) {
          running = 0;
        }
      }
      day = addDays(day, 1);
    }
    return best;
  }

  Habit copyWith({
    String? title,
    String? emoji,
    int? accentIndex,
    Set<int>? weekdays,
    Set<String>? completions,
  }) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      accentIndex: accentIndex ?? this.accentIndex,
      weekdays: weekdays ?? this.weekdays,
      createdAt: createdAt,
      completions: completions ?? this.completions,
    );
  }
}
