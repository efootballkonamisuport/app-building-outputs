import 'package:flutter/foundation.dart';

import '../models/habit.dart';

/// In-memory habit state for the whole app.
class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now}) {
    final current = now ?? DateTime.now();
    _today = DateTime(current.year, current.month, current.day);
    _seed();
  }

  static const List<int> palette = <int>[
    0xFF3F6BFA,
    0xFF0E9F6E,
    0xFFE8590C,
    0xFF9C36B5,
    0xFFD6336C,
    0xFF1098AD,
  ];

  final List<Habit> _habits = <Habit>[];
  late final DateTime _today;

  DateTime get today => _today;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalHabits => _habits.length;

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(_today)).length;

  double get todayProgress =>
      totalHabits == 0 ? 0 : completedToday / totalHabits;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak(_today);
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += habit.totalCheckIns;
    }
    return total;
  }

  void toggle(Habit habit, {DateTime? day}) {
    final target = day ?? _today;
    habit.setCompletedOn(target, !habit.isCompletedOn(target));
    notifyListeners();
  }

  void addHabit({required String name, required String emoji}) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        colorValue: palette[_habits.length % palette.length],
      ),
    );
    notifyListeners();
  }

  Habit? removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) {
      return null;
    }
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void insertHabit(int index, Habit habit) {
    final safeIndex = index.clamp(0, _habits.length).toInt();
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  /// Completion ratio for each of the last seven days, oldest first.
  List<double> weeklyProgress() {
    final values = <double>[];
    for (var offset = 6; offset >= 0; offset--) {
      final day = DateTime(_today.year, _today.month, _today.day - offset);
      if (_habits.isEmpty) {
        values.add(0);
      } else {
        final done = _habits.where((habit) => habit.isCompletedOn(day)).length;
        values.add(done / _habits.length);
      }
    }
    return values;
  }

  void _seed() {
    Habit build(
      String id,
      String name,
      String emoji,
      int color,
      List<int> daysAgo,
    ) {
      final habit = Habit(
        id: id,
        name: name,
        emoji: emoji,
        colorValue: color,
      );
      for (final offset in daysAgo) {
        habit.setCompletedOn(
          DateTime(_today.year, _today.month, _today.day - offset),
          true,
        );
      }
      return habit;
    }

    _habits.addAll(<Habit>[
      build('drink-water', 'Drink water', '💧', palette[0], [0, 1, 2, 3, 4]),
      build('read', 'Read 10 pages', '📖', palette[1], [1, 2, 4]),
      build('move', 'Move your body', '🏃', palette[2], [0, 2]),
      build('tidy', 'Tidy up', '🧹', palette[3], [1, 3, 5, 6]),
    ]);
  }
}
