import 'package:flutter/foundation.dart';

import 'habit_dates.dart';
import 'models.dart';

class HabitTrackerController extends ChangeNotifier {
  HabitTrackerController({DateTime? today, bool seed = true})
      : _today = dateOnly(today ?? DateTime.now()),
        _selectedDate = dateOnly(today ?? DateTime.now()) {
    if (seed) {
      _loadSamples();
    }
  }

  final DateTime _today;
  DateTime _selectedDate;
  List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  int _nextId = 100;

  DateTime get today => _today;
  DateTime get selectedDate => _selectedDate;
  bool get isSelectedToday => _selectedDate == _today;
  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  bool get hasHabits => _habits.isNotEmpty;
  int get totalHabits => _habits.length;

  List<DateTime> get recentDays => List<DateTime>.generate(
        7,
        (int index) => _today.subtract(Duration(days: 6 - index)),
      );

  void selectDate(DateTime date) {
    final day = dateOnly(date);
    if (day.isAfter(_today) || day == _selectedDate) return;
    _selectedDate = day;
    notifyListeners();
  }

  void selectToday() => selectDate(_today);

  bool isCompleted(String habitId, [DateTime? date]) {
    final completed = _completions[dateKey(date ?? _selectedDate)];
    return completed != null && completed.contains(habitId);
  }

  bool isCompletedToday(String habitId) => isCompleted(habitId, _today);

  int completedCount(DateTime date) {
    final completed = _completions[dateKey(date)];
    if (completed == null) return 0;
    return _habits.where((Habit habit) => completed.contains(habit.id)).length;
  }

  double progress(DateTime date) {
    if (_habits.isEmpty) return 0;
    return completedCount(date) / _habits.length;
  }

  bool toggleHabit(String habitId, {DateTime? date}) {
    final target = dateOnly(date ?? _selectedDate);
    if (target.isAfter(_today)) return false;
    if (!_habits.any((Habit habit) => habit.id == habitId)) return false;

    final key = dateKey(target);
    final completed = _completions.putIfAbsent(key, () => <String>{});
    final wasCompleted = completed.contains(habitId);
    if (wasCompleted) {
      completed.remove(habitId);
    } else {
      completed.add(habitId);
    }
    if (completed.isEmpty) {
      _completions.remove(key);
    }
    notifyListeners();
    return !wasCompleted;
  }

  int currentStreak(String habitId) {
    var cursor = _today;
    if (!isCompleted(habitId, cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var streak = 0;
    while (isCompleted(habitId, cursor)) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int bestStreak(String habitId) {
    final days = _completions.entries
        .where((MapEntry<String, Set<String>> entry) =>
            entry.value.contains(habitId))
        .map((MapEntry<String, Set<String>> entry) => dateFromKey(entry.key))
        .toList()
      ..sort();

    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      if (previous != null && day.difference(previous).inDays == 1) {
        run++;
      } else {
        run = 1;
      }
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }

  int bestStreakOverall() {
    var best = 0;
    for (final habit in _habits) {
      final value = bestStreak(habit.id);
      if (value > best) best = value;
    }
    return best;
  }

  int weekCompletedFor(String habitId) =>
      recentDays.where((DateTime day) => isCompleted(habitId, day)).length;

  int get weekCheckIns => recentDays.fold<int>(
        0,
        (int sum, DateTime day) => sum + completedCount(day),
      );

  int get weekPossible => _habits.length * 7;

  double get weekProgress =>
      weekPossible == 0 ? 0 : weekCheckIns / weekPossible;

  int get perfectDays => recentDays
      .where((DateTime day) =>
          _habits.isNotEmpty && completedCount(day) == _habits.length)
      .length;

  bool hasHabitNamed(String name, {String? excludingId}) {
    final normalized = name.trim().toLowerCase();
    return _habits.any((Habit habit) =>
        habit.id != excludingId && habit.name.toLowerCase() == normalized);
  }

  void addHabit({
    required String name,
    required String cue,
    required HabitIcon icon,
  }) {
    final trimmedName = name.trim();
    if (trimmedName.isEmpty) return;
    final tone = HabitTone.values[_habits.length % HabitTone.values.length];
    _habits = <Habit>[
      ..._habits,
      Habit(
        id: 'habit-${_nextId++}',
        name: trimmedName,
        cue: cue.trim(),
        icon: icon,
        tone: tone,
      ),
    ];
    notifyListeners();
  }

  void updateHabit(
    String habitId, {
    required String name,
    required String cue,
    required HabitIcon icon,
  }) {
    final index = _habits.indexWhere((Habit habit) => habit.id == habitId);
    final trimmedName = name.trim();
    if (index < 0 || trimmedName.isEmpty) return;
    _habits = List<Habit>.of(_habits)
      ..[index] = _habits[index].copyWith(
        name: trimmedName,
        cue: cue.trim(),
        icon: icon,
      );
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits = _habits.where((Habit habit) => habit.id != habitId).toList();
    for (final completed in _completions.values) {
      completed.remove(habitId);
    }
    _completions.removeWhere(
      (String _, Set<String> completed) => completed.isEmpty,
    );
    notifyListeners();
  }

  void restoreSamples() {
    _loadSamples();
    _selectedDate = _today;
    notifyListeners();
  }

  void clearAll() {
    _habits = <Habit>[];
    _completions.clear();
    _selectedDate = _today;
    notifyListeners();
  }

  void _loadSamples() {
    _habits = const <Habit>[
      Habit(
        id: 'morning-stretch',
        name: 'Morning stretch',
        cue: 'After waking up',
        icon: HabitIcon.stretch,
        tone: HabitTone.primary,
      ),
      Habit(
        id: 'drink-water',
        name: 'Drink water',
        cue: 'With each meal',
        icon: HabitIcon.water,
        tone: HabitTone.secondary,
      ),
      Habit(
        id: 'read-pages',
        name: 'Read 10 pages',
        cue: 'Before bed',
        icon: HabitIcon.read,
        tone: HabitTone.tertiary,
      ),
      Habit(
        id: 'walk-outside',
        name: 'Walk outside',
        cue: 'After lunch',
        icon: HabitIcon.walk,
        tone: HabitTone.primary,
      ),
    ];

    const Map<String, List<bool>> patterns = <String, List<bool>>{
      'morning-stretch': <bool>[true, true, false, true, true, true, true],
      'drink-water': <bool>[true, true, true, true, false, true, true],
      'read-pages': <bool>[false, true, true, false, true, true, false],
      'walk-outside': <bool>[true, false, true, true, false, true, false],
    };

    _completions.clear();
    for (var index = 0; index < 7; index++) {
      final day = _today.subtract(Duration(days: 6 - index));
      final completed = <String>{};
      for (final entry in patterns.entries) {
        if (entry.value[index]) completed.add(entry.key);
      }
      if (completed.isNotEmpty) {
        _completions[dateKey(day)] = completed;
      }
    }
    _nextId = 100;
  }
}
