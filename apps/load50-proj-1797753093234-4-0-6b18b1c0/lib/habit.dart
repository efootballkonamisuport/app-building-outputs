import 'package:flutter/foundation.dart';

const List<String> weekdayShort = [
  'Mon',
  'Tue',
  'Wed',
  'Thu',
  'Fri',
  'Sat',
  'Sun',
];

const List<String> weekdayLong = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

const List<String> monthLong = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

DateTime dayOnly(DateTime date) => DateTime(date.year, date.month, date.day);

String dayKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime parseDayKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

String formatShortDate(DateTime date) =>
    '${weekdayShort[date.weekday - 1]}, ${monthLong[date.month - 1]} ${date.day}';

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.accentIndex,
    required this.createdAt,
    Set<String>? completions,
  }) : completions = completions ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final int accentIndex;
  final DateTime createdAt;
  final Set<String> completions;

  bool isDone(DateTime day) => completions.contains(dayKey(day));

  void toggle(DateTime day) {
    final key = dayKey(day);
    if (!completions.add(key)) {
      completions.remove(key);
    }
  }

  int currentStreak(DateTime today) {
    var day = dayOnly(today);
    if (!isDone(day)) {
      day = day.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isDone(day)) {
      streak += 1;
      day = day.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get totalCheckIns => completions.length;

  int get longestStreak {
    final days = completions.map(parseDayKey).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      if (previous != null && day.difference(previous).inDays == 1) {
        run += 1;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
      previous = day;
    }
    return best;
  }
}

class DayProgress {
  const DayProgress({
    required this.day,
    required this.done,
    required this.total,
    required this.isToday,
  });

  final DateTime day;
  final int done;
  final int total;
  final bool isToday;

  String get label => weekdayShort[day.weekday - 1];

  double get ratio => total == 0 ? 0 : done / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    _seed(dayOnly(now ?? DateTime.now()));
  }

  final List<Habit> _habits = <Habit>[];
  int _nextAccent = 0;
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get habitCount => _habits.length;

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDone(day)).length;

  double progressOn(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return completedOn(day) / _habits.length;
  }

  void toggle(Habit habit, DateTime day) {
    habit.toggle(day);
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      emoji: emoji,
      accentIndex: _nextAccent++,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int indexOf(Habit habit) => _habits.indexOf(habit);

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) {
      return;
    }
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  int get totalCheckIns =>
      _habits.fold(0, (total, habit) => total + habit.totalCheckIns);

  int get longestStreak => _habits.fold(
        0,
        (best, habit) =>
            habit.longestStreak > best ? habit.longestStreak : best,
      );

  int bestCurrentStreak(DateTime today) => _habits.fold(0, (best, habit) {
        final streak = habit.currentStreak(today);
        return streak > best ? streak : best;
      });

  List<DayProgress> lastSevenDays(DateTime today) {
    final days = <DayProgress>[];
    final base = dayOnly(today);
    for (var offset = 6; offset >= 0; offset -= 1) {
      final day = base.subtract(Duration(days: offset));
      days.add(
        DayProgress(
          day: day,
          done: completedOn(day),
          total: _habits.length,
          isToday: offset == 0,
        ),
      );
    }
    return days;
  }

  double weekCompletion(DateTime today) {
    if (_habits.isEmpty) {
      return 0;
    }
    final days = lastSevenDays(today);
    final done = days.fold(0, (total, day) => total + day.done);
    return done / (_habits.length * days.length);
  }

  List<Habit> habitsByStreak(DateTime today) {
    final sorted = List<Habit>.from(_habits);
    sorted.sort(
      (a, b) => b.currentStreak(today).compareTo(a.currentStreak(today)),
    );
    return sorted;
  }

  void _seed(DateTime today) {
    _habits.addAll([
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        accentIndex: _nextAccent++,
        createdAt: today.subtract(const Duration(days: 18)),
        completions: _past(today, const [0, 1, 2, 3, 4, 6, 8]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Read for ten minutes',
        emoji: '📚',
        accentIndex: _nextAccent++,
        createdAt: today.subtract(const Duration(days: 12)),
        completions: _past(today, const [0, 1, 2, 4, 5, 7]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Move your body',
        emoji: '🏃',
        accentIndex: _nextAccent++,
        createdAt: today.subtract(const Duration(days: 9)),
        completions: _past(today, const [1, 2, 5, 6]),
      ),
      Habit(
        id: 'habit-${_nextId++}',
        name: 'Plan tomorrow',
        emoji: '📝',
        accentIndex: _nextAccent++,
        createdAt: today.subtract(const Duration(days: 5)),
        completions: _past(today, const [2, 4]),
      ),
    ]);
  }

  Set<String> _past(DateTime today, List<int> daysAgo) => daysAgo
      .map((offset) => dayKey(today.subtract(Duration(days: offset))))
      .toSet();
}
