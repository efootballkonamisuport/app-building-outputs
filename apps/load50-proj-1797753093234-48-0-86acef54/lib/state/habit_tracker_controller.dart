import 'package:flutter/foundation.dart';

import '../models/habit.dart';
import '../utils/date_utils.dart';

class HabitTrackerController extends ChangeNotifier {
  HabitTrackerController({DateTime? now, bool seed = true})
      : today = dateOnly(now ?? DateTime.now()) {
    if (seed) _seedSampleHabits();
  }

  final DateTime today;
  final List<Habit> _habits = <Habit>[];
  int _nextId = 1;

  List<Habit> get habits => List.unmodifiable(_habits);

  bool get hasHabits => _habits.isNotEmpty;

  List<Habit> habitsForDay(DateTime day) => _habits
      .where((habit) => habit.isScheduledOn(day))
      .toList(growable: false);

  int scheduledCount(DateTime day) =>
      _habits.where((habit) => habit.isScheduledOn(day)).length;

  int completedCount(DateTime day) => _habits
      .where((habit) => habit.isScheduledOn(day) && habit.isCompletedOn(day))
      .length;

  double completionRate(DateTime day) {
    final scheduled = scheduledCount(day);
    if (scheduled == 0) return 0;
    return completedCount(day) / scheduled;
  }

  bool isDayComplete(DateTime day) {
    final scheduled = scheduledCount(day);
    return scheduled > 0 && completedCount(day) == scheduled;
  }

  int get topCurrentStreak {
    var top = 0;
    for (final habit in _habits) {
      final streak = habit.currentStreak(today);
      if (streak > top) top = streak;
    }
    return top;
  }

  int get bestEverStreak {
    var top = 0;
    for (final habit in _habits) {
      final streak = habit.bestStreak(today);
      if (streak > top) top = streak;
    }
    return top;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in _habits) {
      total += habit.totalCompletions;
    }
    return total;
  }

  bool toggleCompletion(String habitId, DateTime day) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return false;

    final habit = _habits[index];
    final key = dateKey(day);
    final updated = Set<String>.from(habit.completions);
    final completed = !updated.remove(key);
    if (completed) updated.add(key);

    _habits[index] = habit.copyWith(completions: updated);
    notifyListeners();
    return completed;
  }

  Habit addHabit({
    required String title,
    required String emoji,
    required int accentIndex,
    required Set<int> weekdays,
  }) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      title: title.trim(),
      emoji: emoji,
      accentIndex: accentIndex,
      weekdays: weekdays,
      createdAt: today,
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(Habit habit) {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) return;
    _habits[index] = habit;
    notifyListeners();
  }

  Habit? deleteHabit(String habitId) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return null;
    final removed = _habits.removeAt(index);
    notifyListeners();
    return removed;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((item) => item.id == habit.id)) return;
    final safeIndex =
        index < 0 ? 0 : (index > _habits.length ? _habits.length : index);
    _habits.insert(safeIndex, habit);
    notifyListeners();
  }

  void _seedSampleHabits() {
    const allDays = <int>{
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    };
    const weekdays = <int>{
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
    };
    const stretchDays = <int>{
      DateTime.monday,
      DateTime.wednesday,
      DateTime.friday,
      DateTime.sunday,
    };

    Set<String> offsets(Iterable<int> daysAgo, Set<int> schedule) {
      final result = <String>{};
      for (final offset in daysAgo) {
        final day = addDays(today, -offset);
        if (schedule.contains(day.weekday)) result.add(dateKey(day));
      }
      return result;
    }

    Set<String> history(
      Set<int> schedule,
      int daysBack, {
      Set<int> skipOccurrences = const {},
    }) {
      final result = <String>{};
      var occurrence = 0;
      for (var offset = 1; offset <= daysBack; offset++) {
        final day = addDays(today, -offset);
        if (!schedule.contains(day.weekday)) continue;
        occurrence++;
        if (skipOccurrences.contains(occurrence)) continue;
        result.add(dateKey(day));
      }
      return result;
    }

    _habits.addAll([
      Habit(
        id: 'seed-water',
        title: 'Drink 2L of water',
        emoji: '💧',
        accentIndex: 4,
        weekdays: allDays,
        createdAt: addDays(today, -27),
        completions: offsets(
          const [
            1,
            2,
            3,
            4,
            5,
            6,
            8,
            9,
            10,
            11,
            13,
            14,
            15,
            16,
            17,
            19,
            20,
            21,
            22,
            24,
            25,
            26
          ],
          allDays,
        ),
      ),
      Habit(
        id: 'seed-move',
        title: 'Move for 20 minutes',
        emoji: '🏃',
        accentIndex: 2,
        weekdays: allDays,
        createdAt: addDays(today, -20),
        completions: offsets(
          const [1, 3, 4, 6, 7, 8, 10, 11, 13, 14, 15, 17, 18, 19],
          allDays,
        ),
      ),
      Habit(
        id: 'seed-read',
        title: 'Read 10 pages',
        emoji: '📚',
        accentIndex: 0,
        weekdays: allDays,
        createdAt: addDays(today, -30),
        completions: offsets(
          const [
            0,
            1,
            2,
            3,
            4,
            5,
            6,
            7,
            8,
            10,
            11,
            12,
            13,
            14,
            16,
            17,
            18,
            19,
            20,
            22,
            23,
            24
          ],
          allDays,
        ),
      ),
      Habit(
        id: 'seed-tidy',
        title: 'Tidy desk for 5 minutes',
        emoji: '🧹',
        accentIndex: 1,
        weekdays: weekdays,
        createdAt: addDays(today, -35),
        completions: history(
          weekdays,
          35,
          skipOccurrences: const {3, 8, 15, 21},
        ),
      ),
      Habit(
        id: 'seed-stretch',
        title: 'Evening stretch',
        emoji: '🧘',
        accentIndex: 3,
        weekdays: stretchDays,
        createdAt: addDays(today, -35),
        completions: history(
          stretchDays,
          35,
          skipOccurrences: const {2, 5, 11, 16},
        ),
      ),
    ]);
  }
}
