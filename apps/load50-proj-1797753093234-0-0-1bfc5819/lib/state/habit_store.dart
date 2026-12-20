import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.completed,
    required this.total,
  });

  final DateTime date;
  final int completed;
  final int total;

  double get fraction => total == 0 ? 0 : completed / total;
  bool get isComplete => total > 0 && completed == total;
}

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime? now})
      : _seedDate = DateUtils.dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime _seedDate;
  final List<Habit> _habits = <Habit>[];
  bool hapticsEnabled = true;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  DateTime get today => DateUtils.dateOnly(DateTime.now());

  int get totalHabits => _habits.length;

  bool isCompletedToday(Habit habit) => habit.isCompletedOn(today);

  int get completedToday =>
      _habits.where((habit) => habit.isCompletedOn(today)).length;

  double get todayFraction =>
      totalHabits == 0 ? 0 : completedToday / totalHabits;

  int get totalCheckIns =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCheckIns);

  int get bestStreak => _habits.fold<int>(
      0, (best, habit) => habit.bestStreak > best ? habit.bestStreak : best);

  List<DayProgress> get lastSevenDays {
    final end = today;
    return List<DayProgress>.generate(7, (index) {
      final date = end.subtract(Duration(days: 6 - index));
      final completed =
          _habits.where((habit) => habit.isCompletedOn(date)).length;
      final total = _habits.where((habit) {
        return !DateUtils.dateOnly(habit.createdAt).isAfter(date);
      }).length;
      return DayProgress(
        date: date,
        completed: completed,
        total: total,
      );
    });
  }

  double get weekFraction {
    final days = lastSevenDays;
    final possible = days.fold<int>(0, (sum, day) => sum + day.total);
    if (possible == 0) return 0;
    final done = days.fold<int>(0, (sum, day) => sum + day.completed);
    return done / possible;
  }

  int get weekCheckIns =>
      lastSevenDays.fold<int>(0, (sum, day) => sum + day.completed);

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  void toggleToday(String id) {
    final habit = habitById(id);
    if (habit == null) return;
    habit.toggle(today);
    _tick(HapticFeedback.lightImpact);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}',
        name: trimmed,
        emoji: emoji,
        color: color,
        createdAt: today,
      ),
    );
    _tick(HapticFeedback.mediumImpact);
    notifyListeners();
  }

  int removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index == -1) return -1;
    _habits.removeAt(index);
    _tick(HapticFeedback.mediumImpact);
    notifyListeners();
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    final safeIndex = index.clamp(0, _habits.length);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void clearToday() {
    final key = Habit.dayKey(today);
    for (final habit in _habits) {
      habit.completedDays.remove(key);
    }
    _tick(HapticFeedback.mediumImpact);
    notifyListeners();
  }

  void resetDemoData() {
    _habits.clear();
    _seed();
    _tick(HapticFeedback.mediumImpact);
    notifyListeners();
  }

  void setHapticsEnabled(bool value) {
    hapticsEnabled = value;
    if (value) HapticFeedback.selectionClick();
    notifyListeners();
  }

  void selectionTick() => _tick(HapticFeedback.selectionClick);

  void _tick(Future<void> Function() feedback) {
    if (hapticsEnabled) feedback();
  }

  void _seed() {
    Habit build({
      required String id,
      required String name,
      required String emoji,
      required Color color,
      required List<int> offsets,
    }) {
      return Habit(
        id: id,
        name: name,
        emoji: emoji,
        color: color,
        createdAt: _seedDate.subtract(const Duration(days: 21)),
        completions: offsets
            .map((offset) =>
                Habit.dayKey(_seedDate.subtract(Duration(days: offset))))
            .toSet(),
      );
    }

    _habits.addAll(<Habit>[
      build(
        id: 'habit-stretch',
        name: 'Morning stretch',
        emoji: '🧘',
        color: const Color(0xFF2E7D6B),
        offsets: <int>[1, 2, 3, 5, 6],
      ),
      build(
        id: 'habit-read',
        name: 'Read 10 pages',
        emoji: '📖',
        color: const Color(0xFF5B5F97),
        offsets: <int>[0, 1, 2, 4, 6],
      ),
      build(
        id: 'habit-water',
        name: 'Drink more water',
        emoji: '💧',
        color: const Color(0xFF3B6EA5),
        offsets: <int>[1, 2, 3, 4, 5],
      ),
    ]);
  }
}
