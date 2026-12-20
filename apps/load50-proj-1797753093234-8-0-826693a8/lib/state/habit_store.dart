import 'package:flutter/foundation.dart';

import '../models.dart';

class HabitStore extends ChangeNotifier {
  HabitStore.seeded() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get total => _habits.length;

  int get doneToday => _habits.where((Habit h) => h.isDoneToday).length;

  double get todayProgress => total == 0 ? 0 : doneToday / total;

  bool get allDoneToday => total > 0 && doneToday == total;

  bool isDoneToday(Habit habit) => habit.isDoneToday;

  int currentStreak(Habit habit) => habit.currentStreak(DateTime.now());

  int get bestStreak {
    int best = 0;
    for (final Habit habit in _habits) {
      final int streak = habit.currentStreak(DateTime.now());
      if (streak > best) best = streak;
    }
    return best;
  }

  List<DateTime> get lastSevenDays {
    final DateTime today = dayOnly(DateTime.now());
    return List<DateTime>.generate(
      7,
      (int i) => today.subtract(Duration(days: 6 - i)),
    );
  }

  double completionOn(DateTime day) {
    if (total == 0) return 0;
    final int done = _habits.where((Habit h) => h.isDone(day)).length;
    return done / total;
  }

  double get sevenDayAverage {
    final List<DateTime> days = lastSevenDays;
    if (total == 0) return 0;
    double sum = 0;
    for (final DateTime day in days) {
      sum += completionOn(day);
    }
    return sum / days.length;
  }

  int doneOn(DateTime day) => _habits.where((Habit h) => h.isDone(day)).length;

  void toggle(Habit habit, {DateTime? day}) {
    habit.toggle(day ?? DateTime.now());
    notifyListeners();
  }

  void markAllDone() {
    final DateTime now = DateTime.now();
    for (final Habit habit in _habits) {
      habit.completions.add(dateKey(now));
    }
    notifyListeners();
  }

  void resetToday() {
    final String key = dateKey(DateTime.now());
    for (final Habit habit in _habits) {
      habit.completions.remove(key);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required String emoji,
    int? colorIndex,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      name: name.trim(),
      emoji: emoji,
      colorIndex: colorIndex ?? (_habits.length % 6),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  int indexOf(Habit habit) => _habits.indexOf(habit);

  Habit? removeHabit(Habit habit) {
    final int index = _habits.indexOf(habit);
    if (index == -1) return null;
    _habits.removeAt(index);
    notifyListeners();
    return habit;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.contains(habit)) return;
    final int safeIndex =
        index < 0 ? 0 : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seed() {
    final DateTime now = DateTime.now();
    const List<(String, String)> seeds = <(String, String)>[
      ('Drink water', '💧'),
      ('Read 10 pages', '📖'),
      ('Walk 20 minutes', '🚶'),
      ('Meditate', '🧘'),
      ('Lights out by 11', '🌙'),
    ];

    for (int i = 0; i < seeds.length; i += 1) {
      final Habit habit = Habit(
        id: 'habit-${_nextId++}',
        name: seeds[i].$1,
        emoji: seeds[i].$2,
        colorIndex: i % 6,
        createdAt: now.subtract(const Duration(days: 14)),
      );
      for (int back = 1; back <= 6; back += 1) {
        if ((i + back) % 3 != 0) {
          habit.completions.add(
            dateKey(now.subtract(Duration(days: back))),
          );
        }
      }
      if (i < 2) {
        habit.completions.add(dateKey(now));
      }
      _habits.add(habit);
    }
  }
}
