import 'package:flutter/foundation.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore();

  final List<Habit> _habits = <Habit>[];
  bool _isLoading = true;
  bool _disposed = false;
  int _nextId = 0;

  bool get isLoading => _isLoading;
  bool get isEmpty => _habits.isEmpty;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  int get totalHabits => _habits.length;

  int get doneToday {
    final now = DateTime.now();
    return _habits.where((habit) => habit.isDoneOn(now)).length;
  }

  double get todayProgress => _habits.isEmpty ? 0 : doneToday / _habits.length;

  int get bestStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak();
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get totalCompletions =>
      _habits.fold<int>(0, (sum, habit) => sum + habit.totalCompletions);

  double get weeklyProgress {
    if (_habits.isEmpty) {
      return 0;
    }
    var done = 0;
    for (final habit in _habits) {
      done += habit.completionsInLastDays(7);
    }
    return done / (_habits.length * 7);
  }

  Future<void> load() async {
    if (!_isLoading) {
      return;
    }
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (_disposed) {
      return;
    }
    _seed();
    _isLoading = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }

  void _seed() {
    if (_habits.isNotEmpty) {
      return;
    }
    final now = DateTime.now();
    String key(int daysAgo) =>
        Habit.dateKey(now.subtract(Duration(days: daysAgo)));

    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: 'Drink water',
        emoji: '💧',
        completions: <String>{key(1), key(2), key(3)},
      ),
    );
    _habits.add(
      Habit(
        id: 'h${_nextId++}',
        name: 'Move for 20 minutes',
        emoji: '🚶',
        completions: <String>{key(1)},
      ),
    );
    _habits.add(Habit(id: 'h${_nextId++}', name: 'Read 10 pages', emoji: '📖'));
    _habits.add(
      Habit(id: 'h${_nextId++}', name: 'Tidy for 5 minutes', emoji: '🧹'),
    );
  }

  void toggleToday(Habit habit) {
    final now = DateTime.now();
    habit.setDoneOn(now, !habit.isDoneOn(now));
    notifyListeners();
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(id: 'h${_nextId++}', name: name.trim(), emoji: emoji);
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit, {required String name, required String emoji}) {
    habit.name = name.trim();
    habit.emoji = emoji;
    notifyListeners();
  }

  void removeHabit(Habit habit) {
    _habits.remove(habit);
    notifyListeners();
  }
}
