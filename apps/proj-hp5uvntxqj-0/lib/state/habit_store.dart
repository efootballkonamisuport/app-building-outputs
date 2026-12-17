import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DailyProgress {
  const DailyProgress({
    required this.date,
    required this.completed,
    required this.scheduled,
  });

  final DateTime date;
  final int completed;
  final int scheduled;

  double get rate => scheduled == 0 ? 0 : completed / scheduled;
}

class WeeklyHabitStats {
  const WeeklyHabitStats({required this.completed, required this.scheduled});

  final int completed;
  final int scheduled;

  double get rate => scheduled == 0 ? 0 : completed / scheduled;
}

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true, DateTime Function()? clock})
    : _clock = clock ?? DateTime.now {
    if (seed) {
      _seed();
    }
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _idCounter = 0;

  DateTime get now => _clock();

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get activeHabitCount => _habits.length;

  int get totalCompletions => _habits.fold<int>(
    0,
    (int total, Habit habit) => total + habit.completions.length,
  );

  int get bestCurrentStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    return _habits
        .map((Habit habit) => habit.currentStreak(today))
        .reduce((int a, int b) => a > b ? a : b);
  }

  int get bestEverStreak {
    if (_habits.isEmpty) {
      return 0;
    }
    return _habits
        .map((Habit habit) => habit.bestStreak(today))
        .reduce((int a, int b) => a > b ? a : b);
  }

  List<Habit> habitsForDate(DateTime date) {
    final DateTime day = dateOnly(date);
    final List<Habit> result = _habits.where((Habit habit) {
      return !day.isBefore(dateOnly(habit.createdAt)) &&
          habit.isScheduledOn(day);
    }).toList();
    return result;
  }

  int completedCountOn(DateTime date) {
    return habitsForDate(date)
        .where((Habit habit) => habit.isCompletedOn(date))
        .length;
  }

  int scheduledCountOn(DateTime date) => habitsForDate(date).length;

  double completionRateOn(DateTime date) {
    final int scheduled = scheduledCountOn(date);
    if (scheduled == 0) {
      return 0;
    }
    return completedCountOn(date) / scheduled;
  }

  double weeklyCompletionRate(DateTime end) {
    int scheduled = 0;
    int completed = 0;
    for (int i = 0; i < 7; i++) {
      final DateTime day = dateOnly(end).subtract(Duration(days: i));
      scheduled += scheduledCountOn(day);
      completed += completedCountOn(day);
    }
    if (scheduled == 0) {
      return 0;
    }
    return completed / scheduled;
  }

  List<DailyProgress> recentProgress(int days, {DateTime? end}) {
    final DateTime last = dateOnly(end ?? today);
    return List<DailyProgress>.generate(days, (int index) {
      final DateTime day = last.subtract(Duration(days: days - 1 - index));
      return DailyProgress(
        date: day,
        completed: completedCountOn(day),
        scheduled: scheduledCountOn(day),
      );
    });
  }

  WeeklyHabitStats weeklyStatsFor(Habit habit, {DateTime? end}) {
    final DateTime last = dateOnly(end ?? today);
    int completed = 0;
    int scheduled = 0;
    for (int i = 0; i < 7; i++) {
      final DateTime day = last.subtract(Duration(days: i));
      if (day.isBefore(dateOnly(habit.createdAt)) ||
          !habit.isScheduledOn(day)) {
        continue;
      }
      scheduled++;
      if (habit.isCompletedOn(day)) {
        completed++;
      }
    }
    return WeeklyHabitStats(completed: completed, scheduled: scheduled);
  }

  bool toggleCompletion(String id, DateTime date) {
    final int index = _habits.indexWhere((Habit habit) => habit.id == id);
    if (index == -1) {
      return false;
    }
    final Habit habit = _habits[index];
    final bool nowDone = !habit.isCompletedOn(date);
    final Set<String> completions = Set<String>.of(habit.completions);
    final String key = dayKey(date);
    if (nowDone) {
      completions.add(key);
    } else {
      completions.remove(key);
    }
    _habits[index] = habit.copyWith(completions: completions);
    notifyListeners();
    return nowDone;
  }

  Habit addHabit({
    required String title,
    required String emoji,
    required int colorValue,
    required Set<int> weekdays,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_clock().microsecondsSinceEpoch}-${_idCounter++}',
      title: title.trim(),
      emoji: emoji,
      colorValue: colorValue,
      weekdays: weekdays.isEmpty ? <int>{1, 2, 3, 4, 5, 6, 7} : Set<int>.of(weekdays),
      createdAt: dateOnly(_clock()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final int index = _habits.indexWhere((Habit item) => item.id == habit.id);
    if (index == -1) {
      return;
    }
    _habits[index] = habit;
    notifyListeners();
  }

  void deleteHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((Habit habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void _seed() {
    final DateTime todayOnly = dateOnly(_clock());

    Set<String> completionKeys(List<int> offsets) {
      return offsets
          .map(
            (int offset) => dayKey(
              todayOnly.subtract(Duration(days: offset)),
            ),
          )
          .toSet();
    }

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        title: 'شرب الماء',
        emoji: '💧',
        colorValue: 0xFF0F766E,
        weekdays: <int>{1, 2, 3, 4, 5, 6, 7},
        createdAt: todayOnly.subtract(const Duration(days: 28)),
        completions: completionKeys(<int>[
          0, 1, 2, 4, 5, 6, 7, 8, 10, 11, 12, 13, 15, 18,
        ]),
      ),
      Habit(
        id: 'seed-reading',
        title: 'قراءة 20 دقيقة',
        emoji: '📚',
        colorValue: 0xFF7C3AED,
        weekdays: <int>{1, 2, 3, 4, 5, 6, 7},
        createdAt: todayOnly.subtract(const Duration(days: 24)),
        completions: completionKeys(<int>[
          0, 1, 2, 3, 5, 6, 8, 9, 10, 12, 14, 16,
        ]),
      ),
      Habit(
        id: 'seed-exercise',
        title: 'التمرين الصباحي',
        emoji: '🏃',
        colorValue: 0xFFB45309,
        weekdays: <int>{1, 2, 3, 4, 5},
        createdAt: todayOnly.subtract(const Duration(days: 21)),
        completions: completionKeys(<int>[1, 2, 4, 7, 8, 9, 11, 14]),
      ),
      Habit(
        id: 'seed-meditation',
        title: 'تأمل مسائي',
        emoji: '🧘',
        colorValue: 0xFF0E7490,
        weekdays: <int>{1, 2, 3, 4, 5, 6, 7},
        createdAt: todayOnly.subtract(const Duration(days: 18)),
        completions: completionKeys(<int>[
          1, 2, 3, 5, 6, 7, 9, 11, 12, 13, 16,
        ]),
      ),
    ]);
  }
}
