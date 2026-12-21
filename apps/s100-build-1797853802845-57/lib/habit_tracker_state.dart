import 'package:flutter/foundation.dart';

import 'models.dart';

class HabitTrackerState extends ChangeNotifier {
  HabitTrackerState({DateTime? now}) : _today = dateOnly(now ?? DateTime.now()) {
    _seed();
  }

  final DateTime _today;
  final List<Habit> _habits = [];
  final Map<String, Set<String>> _completedOn = {};
  int _nextId = 1;

  DateTime get today => _today;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  String _newId() => 'habit-${_nextId++}';

  DateTime _offsetFromToday(int days) =>
      DateTime(_today.year, _today.month, _today.day + days);

  void _seed() {
    final water = Habit(
      id: _newId(),
      name: 'Drink a glass of water',
      icon: HabitIcon.water,
      accent: HabitAccent.blue,
      schedule: HabitSchedule.daily,
    );
    final walk = Habit(
      id: _newId(),
      name: 'Ten minute walk',
      icon: HabitIcon.walk,
      accent: HabitAccent.teal,
      schedule: HabitSchedule.daily,
    );
    final read = Habit(
      id: _newId(),
      name: 'Read ten pages',
      icon: HabitIcon.read,
      accent: HabitAccent.amber,
      schedule: HabitSchedule.daily,
    );
    final stretch = Habit(
      id: _newId(),
      name: 'Evening stretch',
      icon: HabitIcon.stretch,
      accent: HabitAccent.violet,
      schedule: HabitSchedule.daily,
    );
    _habits.addAll([water, walk, read, stretch]);

    for (final daysAgo in [1, 2, 3, 4, 5]) {
      _markCompleted(water.id, _offsetFromToday(-daysAgo));
    }
    for (final daysAgo in [1, 2]) {
      _markCompleted(walk.id, _offsetFromToday(-daysAgo));
    }
    for (final daysAgo in [1, 3, 4]) {
      _markCompleted(read.id, _offsetFromToday(-daysAgo));
    }
    for (final daysAgo in [0, 1, 2]) {
      _markCompleted(stretch.id, _offsetFromToday(-daysAgo));
    }
  }

  void _markCompleted(String habitId, DateTime day) {
    _completedOn.putIfAbsent(habitId, () => <String>{}).add(dateKey(day));
  }

  Habit? habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) return habit;
    }
    return null;
  }

  List<Habit> habitsFor(DateTime day) {
    return _habits.where((habit) => habit.schedule.isScheduledOn(day)).toList();
  }

  bool isScheduledOn(Habit habit, DateTime day) =>
      habit.schedule.isScheduledOn(day);

  bool isCompleted(String habitId, DateTime day) =>
      _completedOn[habitId]?.contains(dateKey(day)) ?? false;

  int scheduledCount(DateTime day) {
    var total = 0;
    for (final habit in _habits) {
      if (habit.schedule.isScheduledOn(day)) total++;
    }
    return total;
  }

  int completedCount(DateTime day) {
    var total = 0;
    for (final habit in _habits) {
      if (habit.schedule.isScheduledOn(day) && isCompleted(habit.id, day)) {
        total++;
      }
    }
    return total;
  }

  double completionRate(DateTime day) {
    final total = scheduledCount(day);
    if (total == 0) return 0;
    return completedCount(day) / total;
  }

  void toggleCompletion(String habitId) {
    final habit = habitById(habitId);
    if (habit == null || !habit.schedule.isScheduledOn(_today)) return;
    final dates = _completedOn.putIfAbsent(habitId, () => <String>{});
    final key = dateKey(_today);
    if (!dates.remove(key)) dates.add(key);
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required HabitIcon icon,
    required HabitAccent accent,
    required HabitSchedule schedule,
  }) {
    final habit = Habit(
      id: _newId(),
      name: name.trim(),
      icon: icon,
      accent: accent,
      schedule: schedule,
    );
    _habits.add(habit);
    _completedOn[habit.id] = <String>{};
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((habit) => habit.id == updated.id);
    if (index == -1) return;
    _habits[index] = updated;
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    final removed = _habits.length;
    _habits.removeWhere((habit) => habit.id == habitId);
    if (_habits.length == removed) return;
    _completedOn.remove(habitId);
    notifyListeners();
  }

  int currentStreak(Habit habit) {
    var cursor = _today;
    if (!habit.schedule.isScheduledOn(cursor) ||
        !isCompleted(habit.id, cursor)) {
      cursor = DateTime(_today.year, _today.month, _today.day - 1);
    }
    var streak = 0;
    for (var i = 0; i < 3660; i++) {
      if (habit.schedule.isScheduledOn(cursor)) {
        if (!isCompleted(habit.id, cursor)) break;
        streak++;
      }
      cursor = DateTime(cursor.year, cursor.month, cursor.day - 1);
    }
    return streak;
  }

  int weeklyDone(Habit habit) {
    var total = 0;
    for (var daysAgo = 0; daysAgo < 7; daysAgo++) {
      final day = _offsetFromToday(-daysAgo);
      if (habit.schedule.isScheduledOn(day) && isCompleted(habit.id, day)) {
        total++;
      }
    }
    return total;
  }

  int weeklyTarget(Habit habit) {
    var total = 0;
    for (var daysAgo = 0; daysAgo < 7; daysAgo++) {
      if (habit.schedule.isScheduledOn(_offsetFromToday(-daysAgo))) total++;
    }
    return total;
  }

  List<DaySummary> get lastSevenDays {
    return List.generate(7, (index) {
      final day = _offsetFromToday(index - 6);
      return DaySummary(
        date: day,
        completed: completedCount(day),
        scheduled: scheduledCount(day),
      );
    });
  }

  int get weeklyCompleted {
    var total = 0;
    for (final day in lastSevenDays) {
      total += day.completed;
    }
    return total;
  }

  int get weeklyScheduled {
    var total = 0;
    for (final day in lastSevenDays) {
      total += day.scheduled;
    }
    return total;
  }

  double get weeklyRate =>
      weeklyScheduled == 0 ? 0 : weeklyCompleted / weeklyScheduled;

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) best = streak;
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += _completedOn[habit.id]?.length ?? 0;
    }
    return total;
  }
}
