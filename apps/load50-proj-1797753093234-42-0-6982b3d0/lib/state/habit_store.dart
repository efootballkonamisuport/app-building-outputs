import 'package:flutter/foundation.dart';

import '../models/date_utils.dart';
import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({bool seed = true}) : _habits = seed ? _seedHabits() : <Habit>[];

  final List<Habit> _habits;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get today => dateOnly(DateTime.now());

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int get doneToday => _habits.where((Habit h) => h.isDone(today)).length;

  double get todayRatio => total == 0 ? 0 : doneToday / total;

  int get todayPercent => (todayRatio * 100).round();

  bool isDone(Habit habit) => habit.isDone(today);

  int streakFor(Habit habit) => habit.currentStreak(today);

  void toggleHabit(Habit habit) {
    habit.toggle(today);
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: DateTime.now().microsecondsSinceEpoch.toString(),
        name: trimmed,
        emoji: emoji,
        colorIndex: _habits.length,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }

  double ratioFor(DateTime date) {
    if (_habits.isEmpty) {
      return 0;
    }
    final DateTime day = dateOnly(date);
    final int done = _habits.where((Habit h) => h.isDone(day)).length;
    return done / _habits.length;
  }

  List<DayProgress> lastSevenDays() {
    final DateTime end = today;
    return List<DayProgress>.generate(7, (int i) {
      final DateTime day = end.subtract(Duration(days: 6 - i));
      return DayProgress(date: day, ratio: ratioFor(day));
    });
  }

  int get perfectDaysThisWeek {
    int count = 0;
    for (int i = 0; i < 7; i++) {
      final DateTime day = today.subtract(Duration(days: i));
      if (_habits.isNotEmpty && ratioFor(day) >= 0.999) {
        count++;
      }
    }
    return count;
  }

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak(today);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCheckIns {
    int total = 0;
    for (final Habit habit in _habits) {
      total += habit.completed.length;
    }
    return total;
  }

  static List<Habit> _seedHabits() {
    final DateTime today = dateOnly(DateTime.now());

    final Habit water = Habit(
      id: 'water',
      name: 'Drink water',
      emoji: '💧',
      colorIndex: 1,
    );
    for (int i = 1; i <= 3; i++) {
      water.completed.add(dateKey(today.subtract(Duration(days: i))));
    }

    final Habit walk = Habit(
      id: 'walk',
      name: 'Walk 20 minutes',
      emoji: '🏃',
      colorIndex: 0,
    );
    walk.completed.add(dateKey(today.subtract(const Duration(days: 1))));

    final Habit read = Habit(
      id: 'read',
      name: 'Read 10 pages',
      emoji: '📖',
      colorIndex: 3,
    );

    return <Habit>[water, walk, read];
  }
}

class DayProgress {
  const DayProgress({required this.date, required this.ratio});

  final DateTime date;
  final double ratio;
}
