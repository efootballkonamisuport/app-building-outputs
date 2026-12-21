import 'package:flutter/foundation.dart';

import 'models.dart';

const List<int> habitPalette = [
  0xFF2F6F5E,
  0xFF3D6FB6,
  0xFFB4642A,
  0xFF7A5AB8,
  0xFFB0476B,
];

/// In-memory habit state shared by every screen.
class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seedStarterHabits();
  }

  final List<Habit> _habits = [];
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  int get totalCount => _habits.length;

  int get doneTodayCount =>
      _habits.where((habit) => habit.isDoneOn(DateTime.now())).length;

  double get todayProgress =>
      _habits.isEmpty ? 0 : doneTodayCount / _habits.length;

  bool get allDoneToday =>
      _habits.isNotEmpty && doneTodayCount == _habits.length;

  int get bestStreak {
    var best = 0;
    final now = DateTime.now();
    for (final habit in _habits) {
      final streak = habit.currentStreak(now);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get longestEverStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak();
      if (streak > best) best = streak;
    }
    return best;
  }

  double get weekProgress {
    if (_habits.isEmpty) return 0;
    final now = DateTime.now();
    var done = 0;
    for (final habit in _habits) {
      done += (habit.completionRate(now) * 7).round();
    }
    return done / (_habits.length * 7);
  }

  bool toggleToday(Habit habit) {
    final isDone = habit.toggle(DateTime.now());
    notifyListeners();
    return isDone;
  }

  void addHabit({
    required String name,
    required String emoji,
    required int colorValue,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    _habits.add(
      Habit(
        id: 'habit-${DateTime.now().microsecondsSinceEpoch}-${_nextId++}',
        name: trimmed,
        emoji: emoji,
        colorValue: colorValue,
      ),
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    _habits.removeWhere((habit) => habit.id == id);
    notifyListeners();
  }

  void markAllDone() {
    final now = DateTime.now();
    for (final habit in _habits) {
      if (!habit.isDoneOn(now)) habit.toggle(now);
    }
    notifyListeners();
  }

  void resetToday() {
    final now = DateTime.now();
    for (final habit in _habits) {
      if (habit.isDoneOn(now)) habit.toggle(now);
    }
    notifyListeners();
  }

  void clearAll() {
    _habits.clear();
    notifyListeners();
  }

  void restoreStarterHabits() {
    _habits.clear();
    _seedStarterHabits();
    notifyListeners();
  }

  void _seedStarterHabits() {
    final now = DateTime.now();
    String ago(int days) => dayKey(addDays(now, -days));

    _habits.addAll([
      Habit(
        id: 'starter-water',
        name: 'Drink water',
        emoji: '💧',
        colorValue: habitPalette[0],
        completedDays: {ago(0), ago(1), ago(2), ago(3)},
      ),
      Habit(
        id: 'starter-read',
        name: 'Read 10 minutes',
        emoji: '📖',
        colorValue: habitPalette[1],
        completedDays: {ago(1), ago(2), ago(4)},
      ),
      Habit(
        id: 'starter-move',
        name: 'Move your body',
        emoji: '🏃',
        colorValue: habitPalette[2],
        completedDays: {ago(2), ago(4), ago(6)},
      ),
    ]);
  }
}
