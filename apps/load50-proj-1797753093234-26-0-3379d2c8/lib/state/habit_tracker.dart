import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

@immutable
class DaySummary {
  const DaySummary({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  bool get hasSchedule => scheduled > 0;
  bool get isComplete => scheduled > 0 && completed == scheduled;
  double get rate => scheduled == 0 ? 0 : completed / scheduled;
}

@immutable
class HabitTotals {
  const HabitTotals({required this.scheduled, required this.completed});

  final int scheduled;
  final int completed;

  double get rate => scheduled == 0 ? 0 : completed / scheduled;
}

class HabitTracker extends ChangeNotifier {
  HabitTracker({DateTime Function()? clock, bool seed = true})
      : _clock = clock ?? DateTime.now {
    if (seed) {
      _seedStarterHabits();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  List<Habit> habitsFor(DateTime date) {
    final day = dateOnly(date);
    return _habits
        .where(
          (habit) =>
              habit.isScheduledOn(day) &&
              !day.isBefore(dateOnly(habit.createdAt)),
        )
        .toList(growable: false);
  }

  bool isCompleted(String habitId, DateTime date) =>
      _completions[habitId]?.contains(dayKey(date)) ?? false;

  int scheduledCountOn(DateTime date) => habitsFor(date).length;

  int completedCountOn(DateTime date) {
    final day = dateOnly(date);
    return habitsFor(day).where((habit) => isCompleted(habit.id, day)).length;
  }

  double completionRateOn(DateTime date) {
    final scheduled = scheduledCountOn(date);
    return scheduled == 0 ? 0 : completedCountOn(date) / scheduled;
  }

  DaySummary summaryFor(DateTime date) {
    final day = dateOnly(date);
    return DaySummary(
      date: day,
      scheduled: scheduledCountOn(day),
      completed: completedCountOn(day),
    );
  }

  List<DaySummary> recentDays(int count) {
    final now = today;
    return <DaySummary>[
      for (var offset = count - 1; offset >= 0; offset--)
        summaryFor(addDays(now, -offset)),
    ];
  }

  bool toggleHabit(String habitId, DateTime date) {
    if (_findHabit(habitId) == null) {
      return false;
    }
    final day = dateOnly(date);
    final key = dayKey(day);
    final done = _completions.putIfAbsent(habitId, () => <String>{});
    final nowDone = !done.contains(key);
    if (nowDone) {
      done.add(key);
    } else {
      done.remove(key);
    }
    notifyListeners();
    return nowDone;
  }

  Habit addHabit({
    required String name,
    required String emoji,
    required int accentIndex,
    required Set<int> weekdays,
    required DayPart dayPart,
  }) {
    final habit = Habit(
      id: 'habit_${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      accentIndex: accentIndex,
      weekdays: weekdays,
      dayPart: dayPart,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) {
      return;
    }
    _habits[index] = updated;
    notifyListeners();
  }

  ({Habit habit, int index})? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) {
      return null;
    }
    final habit = _habits.removeAt(index);
    notifyListeners();
    return (habit: habit, index: index);
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((item) => item.id == habit.id)) {
      return;
    }
    _habits.insert(index.clamp(0, _habits.length), habit);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    final created = dateOnly(habit.createdAt);
    var cursor = today;
    if (!habit.isScheduledOn(cursor) || !isCompleted(habit.id, cursor)) {
      cursor = _previousScheduled(habit, cursor);
    }
    var streak = 0;
    while (!cursor.isBefore(created) && isCompleted(habit.id, cursor)) {
      streak++;
      cursor = _previousScheduled(habit, cursor);
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    final created = dateOnly(habit.createdAt);
    final now = today;
    var cursor = created;
    var run = 0;
    var best = 0;
    while (!cursor.isAfter(now)) {
      if (habit.isScheduledOn(cursor)) {
        if (isCompleted(habit.id, cursor)) {
          run++;
          if (run > best) {
            best = run;
          }
        } else {
          run = 0;
        }
      }
      cursor = addDays(cursor, 1);
    }
    return best;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += _completions[habit.id]?.length ?? 0;
    }
    return total;
  }

  HabitTotals totalsFor(DateTime start, DateTime end) {
    var scheduled = 0;
    var completed = 0;
    final last = dateOnly(end);
    var cursor = dateOnly(start);
    while (!cursor.isAfter(last)) {
      scheduled += scheduledCountOn(cursor);
      completed += completedCountOn(cursor);
      cursor = addDays(cursor, 1);
    }
    return HabitTotals(scheduled: scheduled, completed: completed);
  }

  HabitTotals totalsForHabit(Habit habit, DateTime start, DateTime end) {
    var scheduled = 0;
    var completed = 0;
    final created = dateOnly(habit.createdAt);
    final last = dateOnly(end);
    var cursor = dateOnly(start);
    while (!cursor.isAfter(last)) {
      if (!cursor.isBefore(created) && habit.isScheduledOn(cursor)) {
        scheduled++;
        if (isCompleted(habit.id, cursor)) {
          completed++;
        }
      }
      cursor = addDays(cursor, 1);
    }
    return HabitTotals(scheduled: scheduled, completed: completed);
  }

  Habit? _findHabit(String habitId) {
    for (final habit in _habits) {
      if (habit.id == habitId) {
        return habit;
      }
    }
    return null;
  }

  DateTime _previousScheduled(Habit habit, DateTime before) {
    var cursor = addDays(before, -1);
    for (var i = 0; i < 7; i++) {
      if (habit.isScheduledOn(cursor)) {
        return cursor;
      }
      cursor = addDays(cursor, -1);
    }
    return cursor;
  }

  void _seedStarterHabits() {
    final now = today;
    final created = addDays(now, -13);

    final water = Habit(
      id: 'habit_${_nextId++}',
      name: 'Drink 8 glasses of water',
      emoji: '💧',
      accentIndex: 0,
      weekdays: allWeekdays,
      dayPart: DayPart.morning,
      createdAt: created,
    );
    final stretch = Habit(
      id: 'habit_${_nextId++}',
      name: 'Morning stretch',
      emoji: '🧘',
      accentIndex: 3,
      weekdays: weekdaySchedule,
      dayPart: DayPart.morning,
      createdAt: created,
    );
    final tidy = Habit(
      id: 'habit_${_nextId++}',
      name: 'Tidy for 5 minutes',
      emoji: '🧹',
      accentIndex: 2,
      weekdays: allWeekdays,
      dayPart: DayPart.afternoon,
      createdAt: created,
    );
    final read = Habit(
      id: 'habit_${_nextId++}',
      name: 'Read 10 minutes',
      emoji: '📖',
      accentIndex: 1,
      weekdays: allWeekdays,
      dayPart: DayPart.evening,
      createdAt: created,
    );
    _habits.addAll(<Habit>[water, stretch, tidy, read]);

    for (var offset = 0; offset <= 13; offset++) {
      final day = addDays(now, -offset);
      if (offset != 4 && offset != 10) {
        _markDone(water, day);
      }
      if (stretch.isScheduledOn(day)) {
        _markDone(stretch, day);
      }
      if (<int>{1, 3, 6, 8, 10, 12}.contains(offset)) {
        _markDone(tidy, day);
      }
      if ((offset >= 1 && offset <= 5) || offset == 9 || offset == 11) {
        _markDone(read, day);
      }
    }
  }

  void _markDone(Habit habit, DateTime day) {
    _completions.putIfAbsent(habit.id, () => <String>{}).add(dayKey(day));
  }
}
