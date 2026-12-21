import 'package:flutter/material.dart';

import '../models/habit.dart';

class HabitStore extends ChangeNotifier {
  HabitStore({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _doneByDay = <String, Set<String>>{};
  int _nextId = 0;

  DateTime get today {
    final now = _clock();
    return DateTime(now.year, now.month, now.day);
  }

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  List<DateTime> get lastSevenDays {
    final base = today;
    return List<DateTime>.unmodifiable(
      List<DateTime>.generate(
        7,
        (int index) => _addDays(base, index - 6),
      ),
    );
  }

  bool isDone(Habit habit, [DateTime? day]) {
    final key = dateKey(day ?? today);
    return _doneByDay[key]?.contains(habit.id) ?? false;
  }

  int doneCount(DateTime day) {
    return _habits.where((Habit habit) => isDone(habit, day)).length;
  }

  double progressFor(DateTime day) {
    if (_habits.isEmpty) {
      return 0;
    }
    return doneCount(day) / _habits.length;
  }

  int get totalCheckIns {
    final activeIds = _habits.map((Habit habit) => habit.id).toSet();
    var total = 0;
    for (final Set<String> day in _doneByDay.values) {
      total += day.where(activeIds.contains).length;
    }
    return total;
  }

  int get weekCheckIns {
    return lastSevenDays.fold<int>(
      0,
      (int sum, DateTime day) => sum + doneCount(day),
    );
  }

  double get weekRate {
    if (_habits.isEmpty) {
      return 0;
    }
    return weekCheckIns / (_habits.length * 7);
  }

  int get bestStreak {
    var best = 0;
    for (final Habit habit in _habits) {
      final streak = bestStreakFor(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int weekCountFor(Habit habit) {
    return lastSevenDays.where((DateTime day) => isDone(habit, day)).length;
  }

  int currentStreak(Habit habit) {
    var cursor = today;
    if (!isDone(habit, cursor)) {
      cursor = _addDays(cursor, -1);
    }

    var streak = 0;
    while (isDone(habit, cursor)) {
      streak++;
      cursor = _addDays(cursor, -1);
    }
    return streak;
  }

  int bestStreakFor(Habit habit) {
    final keys = <String>[];
    for (final MapEntry<String, Set<String>> entry in _doneByDay.entries) {
      if (entry.value.contains(habit.id)) {
        keys.add(entry.key);
      }
    }
    if (keys.isEmpty) {
      return 0;
    }

    keys.sort();
    var best = 1;
    var run = 1;
    for (var index = 1; index < keys.length; index++) {
      final previous = _parseKey(keys[index - 1]);
      final expected = dateKey(_addDays(previous, 1));
      if (expected == keys[index]) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) {
        best = run;
      }
    }
    return best;
  }

  void toggle(Habit habit, {DateTime? day}) {
    if (!_habits.any((Habit item) => item.id == habit.id)) {
      return;
    }
    final key = dateKey(day ?? today);
    final done = _doneByDay.putIfAbsent(key, () => <String>{});
    if (!done.remove(habit.id)) {
      done.add(habit.id);
    }
    notifyListeners();
  }

  Habit addHabit({
    required String name,
    required IconData icon,
    required HabitTone tone,
  }) {
    final habit = _createHabit(name, icon, tone);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit updated) {
    final index = _habits.indexWhere((Habit habit) => habit.id == updated.id);
    if (index == -1) {
      return;
    }
    _habits[index] = updated;
    notifyListeners();
  }

  void removeHabit(String id) {
    _habits.removeWhere((Habit habit) => habit.id == id);
    for (final Set<String> day in _doneByDay.values) {
      day.remove(id);
    }
    notifyListeners();
  }

  void _seed() {
    final water = _createHabit(
      'Drink water',
      Icons.water_drop_rounded,
      HabitTone.teal,
    );
    final move = _createHabit(
      'Move for 20 minutes',
      Icons.directions_walk_rounded,
      HabitTone.coral,
    );
    final read = _createHabit(
      'Read 10 pages',
      Icons.menu_book_rounded,
      HabitTone.amber,
    );

    final base = today;
    for (var offset = 0; offset < 7; offset++) {
      _markDone(water, _addDays(base, -offset));
    }
    for (final int offset in <int>[1, 3, 4]) {
      _markDone(move, _addDays(base, -offset));
    }
    for (final int offset in <int>[1, 2, 5, 6]) {
      _markDone(read, _addDays(base, -offset));
    }
  }

  Habit _createHabit(String name, IconData icon, HabitTone tone) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      icon: icon,
      tone: tone,
    );
    _habits.add(habit);
    return habit;
  }

  void _markDone(Habit habit, DateTime day) {
    _doneByDay.putIfAbsent(dateKey(day), () => <String>{}).add(habit.id);
  }

  static String dateKey(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static DateTime _addDays(DateTime date, int offset) {
    return DateTime(date.year, date.month, date.day + offset);
  }

  static DateTime _parseKey(String key) {
    final parts = key.split('-');
    return DateTime(
      int.parse(parts[0]),
      int.parse(parts[1]),
      int.parse(parts[2]),
    );
  }
}

class HabitScope extends InheritedNotifier<HabitStore> {
  const HabitScope({
    super.key,
    required HabitStore store,
    required super.child,
  }) : super(notifier: store);

  static HabitStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'HabitScope was not found above this widget.');
    return scope!.notifier!;
  }
}
