import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory source of truth for habits and daily check-ins.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get doneToday => _habits.where((habit) => habit.isDoneToday).length;

  int get totalHabits => _habits.length;

  double get todayProgress => _habits.isEmpty ? 0 : doneToday / _habits.length;

  bool get allDoneToday => _habits.isNotEmpty && doneToday == _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak();
      if (streak > best) best = streak;
    }
    return best;
  }

  Habit? get bestStreakHabit {
    if (_habits.isEmpty) return null;
    var best = _habits.first;
    for (final habit in _habits) {
      if (habit.currentStreak() > best.currentStreak()) best = habit;
    }
    return best;
  }

  int get completionsThisWeek {
    var total = 0;
    for (final habit in _habits) {
      total += habit.completionsInLastDays(7);
    }
    return total;
  }

  double get weekRate {
    final stats = lastSevenDays();
    if (stats.isEmpty) return 0;
    final done = stats.fold<int>(0, (sum, stat) => sum + stat.done);
    final total = stats.fold<int>(0, (sum, stat) => sum + stat.total);
    return total == 0 ? 0 : done / total;
  }

  void toggleToday(String id) {
    final habit = _habitById(id);
    if (habit == null) return;
    final key = dayKey(DateTime.now());
    if (!habit.completedDays.remove(key)) {
      habit.completedDays.add(key);
    }
    notifyListeners();
  }

  void addHabit(String name, String emoji, int colorIndex) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        colorIndex: colorIndex,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  /// Oldest to newest, ending today.
  List<DayStat> lastSevenDays([DateTime? from]) {
    final end = dateOnly(from ?? DateTime.now());
    final stats = <DayStat>[];
    for (var i = 6; i >= 0; i--) {
      final day = addDays(end, -i);
      final total = _habits
          .where((habit) => !dateOnly(habit.createdAt).isAfter(day))
          .length;
      final done = _habits.where((habit) => habit.isDoneOn(day)).length;
      stats.add(DayStat(date: day, done: done, total: total));
    }
    return stats;
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    final created = addDays(today, -12);

    Habit build({
      required String name,
      required String emoji,
      required int colorIndex,
      required List<int> daysAgo,
    }) {
      return Habit(
        id: 'seed-${_nextId++}',
        name: name,
        emoji: emoji,
        colorIndex: colorIndex,
        createdAt: created,
        completedDays: daysAgo.map((d) => dayKey(addDays(today, -d))).toSet(),
      );
    }

    _habits.addAll(<Habit>[
      build(
        name: 'Drink water',
        emoji: '💧',
        colorIndex: 5,
        daysAgo: <int>[0, 1, 2, 3, 4, 5, 6],
      ),
      build(
        name: 'Read 20 minutes',
        emoji: '📖',
        colorIndex: 1,
        daysAgo: <int>[1, 2, 3, 5],
      ),
      build(
        name: 'Move for 30 minutes',
        emoji: '🏃',
        colorIndex: 2,
        daysAgo: <int>[1, 3],
      ),
      build(
        name: 'Meditate',
        emoji: '🧘',
        colorIndex: 0,
        daysAgo: <int>[2],
      ),
    ]);
  }
}
