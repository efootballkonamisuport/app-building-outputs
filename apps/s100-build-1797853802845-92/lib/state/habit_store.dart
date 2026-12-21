import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../models/habit.dart';
import '../utils/dates.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get ratio => total == 0 ? 0 : completed / total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, DateTime Function()? clock})
      : _habits = [...?habits],
        _clock = clock ?? DateTime.now;

  factory HabitStore.seeded({DateTime Function()? clock}) {
    final now = (clock ?? DateTime.now)();
    final today = dateOnly(now);

    Habit make(String id, String name, String emoji, List<int> offsets) {
      return Habit(
        id: id,
        name: name,
        emoji: emoji,
        completedDays: {
          for (final offset in offsets) dayKey(addDays(today, -offset)),
        },
      );
    }

    return HabitStore(
      clock: clock,
      habits: [
        make(
          'sample-water',
          'Drink 8 glasses of water',
          '💧',
          [0, 1, 2, 3, 5, 6, 7, 8],
        ),
        make('sample-move', 'Move for 20 minutes', '🏃', [1, 2, 4, 5, 7]),
        make('sample-read', 'Read 10 pages', '📖', [0, 2, 3, 5, 6]),
      ],
    );
  }

  final List<Habit> _habits;
  final DateTime Function() _clock;
  int _idCounter = 0;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get total => _habits.length;

  int completedOn(DateTime day) =>
      _habits.where((habit) => habit.isDoneOn(day)).length;

  int get completedToday => completedOn(today);

  double progressOn(DateTime day) =>
      _habits.isEmpty ? 0 : completedOn(day) / _habits.length;

  double get todayProgress => progressOn(today);

  bool get allDoneToday =>
      _habits.isNotEmpty && completedToday == _habits.length;

  bool isDoneToday(Habit habit) => habit.isDoneOn(today);

  Habit addHabit({required String name, String emoji = '🎯'}) {
    final habit = Habit(
      id: 'habit-${_clock().microsecondsSinceEpoch}-${_idCounter++}',
      name: name.trim(),
      emoji: emoji,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit) {
    if (_habits.any((existing) => existing.id == habit.id)) return;
    _habits.add(habit);
    notifyListeners();
  }

  void toggleHabit(String id, {DateTime? day}) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return;
    _habits[index].toggle(day ?? today);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var cursor = today;
    if (!habit.isDoneOn(cursor)) cursor = addDays(cursor, -1);
    var streak = 0;
    while (habit.isDoneOn(cursor)) {
      streak++;
      cursor = addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreak(Habit habit) {
    if (habit.completedDays.isEmpty) return 0;
    final days = habit.completedDays
        .map(parseDayKey)
        .whereType<DateTime>()
        .toList()
      ..sort();
    if (days.isEmpty) return 0;
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      if (addDays(days[i - 1], 1) == days[i]) {
        run++;
        if (run > best) best = run;
      } else {
        run = 1;
      }
    }
    return best;
  }

  int get bestOverallStreak => _habits.fold(
        0,
        (best, habit) => math.max(best, bestStreak(habit)),
      );

  List<DayProgress> recentDays({int count = 7}) {
    final last = today;
    return List.generate(count, (index) {
      final day = addDays(last, -(count - 1 - index));
      return DayProgress(
        date: day,
        completed: completedOn(day),
        total: _habits.length,
      );
    });
  }

  void resetToday() {
    final key = dayKey(today);
    var changed = false;
    for (final habit in _habits) {
      if (habit.completedDays.remove(key)) changed = true;
    }
    if (changed) notifyListeners();
  }

  void clearAll() {
    if (_habits.isEmpty) return;
    _habits.clear();
    notifyListeners();
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore super.notifier,
    required super.child,
  });

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope is missing above this widget.');
    return scope!.notifier!;
  }
}
