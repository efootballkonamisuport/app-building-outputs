import 'package:flutter/foundation.dart';

import '../models/habit.dart';

typedef HabitRemoval = ({int index, Habit habit});

class HabitStore extends ChangeNotifier {
  HabitStore.seeded({DateTime Function()? clock}) : _clock = clock ?? DateTime.now {
    _seed();
  }

  final DateTime Function() _clock;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  DateTime get today => dateOnly(_clock());

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int get completedToday => _habits.where((habit) => habit.isCompletedOn(today)).length;

  double get todayProgress => totalHabits == 0 ? 0 : completedToday / totalHabits;

  List<DateTime> get lastSevenDays {
    final current = today;
    return List<DateTime>.generate(
      7,
      (index) => DateTime(current.year, current.month, current.day - (6 - index)),
    );
  }

  int completionsOn(DateTime day) => _habits.where((habit) => habit.isCompletedOn(day)).length;

  double completionRateOn(DateTime day) {
    if (totalHabits == 0) return 0;
    return completionsOn(day) / totalHabits;
  }

  int get weekCompletions {
    return lastSevenDays.fold<int>(0, (sum, day) => sum + completionsOn(day));
  }

  int get weekPossible => totalHabits * 7;

  double get weekRate => weekPossible == 0 ? 0 : weekCompletions / weekPossible;

  int weeklyCount(Habit habit) => lastSevenDays.where(habit.isCompletedOn).length;

  Habit? get streakLeader {
    Habit? leader;
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
        leader = habit;
      }
    }
    return leader;
  }

  void _seed() {
    final current = today;

    Set<String> history(List<int> daysAgo) {
      return daysAgo
          .map((offset) => dateKey(DateTime(current.year, current.month, current.day - offset)))
          .toSet();
    }

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink water',
        emoji: '💧',
        toneIndex: 1,
        completedDates: history(<int>[1, 2, 3, 4, 5, 6]),
      ),
      Habit(
        id: 'seed-stretch',
        name: 'Stretch for 5 minutes',
        emoji: '🧘',
        toneIndex: 4,
        completedDates: history(<int>[1, 2, 3, 5, 6]),
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 10 pages',
        emoji: '📖',
        toneIndex: 2,
        completedDates: history(<int>[1, 3, 4, 6]),
      ),
      Habit(
        id: 'seed-tidy',
        name: 'Tidy up for 5 minutes',
        emoji: '🧹',
        toneIndex: 0,
        completedDates: history(<int>[1, 2, 3, 4, 6]),
      ),
    ]);
  }

  int currentStreak(Habit habit) {
    var cursor = today;
    if (!habit.isCompletedOn(cursor)) {
      cursor = previousDay(cursor);
    }
    var streak = 0;
    while (habit.isCompletedOn(cursor)) {
      streak++;
      cursor = previousDay(cursor);
    }
    return streak;
  }

  void toggleCompletion(String habitId, {DateTime? day}) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    final target = dateOnly(day ?? today);
    final habit = _habits[index];
    final nextDates = Set<String>.of(habit.completedDates);
    final key = dateKey(target);
    if (!nextDates.add(key)) {
      nextDates.remove(key);
    }
    _habits[index] = habit.copyWith(completedDates: nextDates);
    notifyListeners();
  }

  void addHabit({
    required String name,
    required String emoji,
    required int toneIndex,
  }) {
    final cleaned = _cleanName(name);
    if (cleaned == null) return;
    _habits.add(
      Habit(
        id: 'habit-${_nextId++}',
        name: cleaned,
        emoji: emoji,
        toneIndex: toneIndex,
        completedDates: const <String>{},
      ),
    );
    notifyListeners();
  }

  void updateHabit(
    String habitId, {
    required String name,
    required String emoji,
    required int toneIndex,
  }) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    final cleaned = _cleanName(name);
    if (cleaned == null) return;
    _habits[index] = _habits[index].copyWith(
      name: cleaned,
      emoji: emoji,
      toneIndex: toneIndex,
    );
    notifyListeners();
  }

  HabitRemoval? removeHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return (index: index, habit: removed);
  }

  void restoreHabit(HabitRemoval removal) {
    if (_habits.any((habit) => habit.id == removal.habit.id)) return;
    final index = removal.index < 0
        ? 0
        : (removal.index > _habits.length ? _habits.length : removal.index);
    _habits.insert(index, removal.habit);
    notifyListeners();
  }

  String? _cleanName(String value) {
    final cleaned = value.trim().replaceAll(RegExp(r'\s+'), ' ');
    return cleaned.isEmpty ? null : cleaned;
  }
}
