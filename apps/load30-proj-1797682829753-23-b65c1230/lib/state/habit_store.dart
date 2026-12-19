import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../utils/dates.dart';

class HabitStore extends ChangeNotifier {
  HabitStore() {
    _seed();
  }

  final List<Habit> _habits = <Habit>[];
  final Map<String, Set<String>> _completions = <String, Set<String>>{};
  bool _loading = true;

  bool get isLoading => _loading;

  List<Habit> get activeHabits =>
      _habits.where((habit) => !habit.archived).toList(growable: false);

  List<Habit> get archivedHabits =>
      _habits.where((habit) => habit.archived).toList(growable: false);

  Future<void> load() async {
    if (!_loading) return;
    await Future<void>.delayed(const Duration(milliseconds: 550));
    _loading = false;
    notifyListeners();
  }

  void _seed() {
    final today = dateOnly(DateTime.now());
    _habits.addAll(<Habit>[
      Habit(
        id: 'h_water',
        name: 'Drink 8 glasses of water',
        icon: Icons.local_drink_outlined,
        color: const Color(0xFF00796B),
      ),
      Habit(
        id: 'h_move',
        name: 'Move for 20 minutes',
        icon: Icons.fitness_center,
        color: const Color(0xFF1976D2),
      ),
      Habit(
        id: 'h_read',
        name: 'Read 10 pages',
        icon: Icons.menu_book_outlined,
        color: const Color(0xFF303F9F),
      ),
      Habit(
        id: 'h_sleep',
        name: 'Wind down by 10 pm',
        icon: Icons.bedtime_outlined,
        color: const Color(0xFF7B1FA2),
      ),
      Habit(
        id: 'h_mind',
        name: 'Practice 5 minutes of mindfulness',
        icon: Icons.self_improvement,
        color: const Color(0xFFE64A19),
      ),
    ]);

    for (var i = 0; i < _habits.length; i++) {
      final habit = _habits[i];
      final set = <String>{};
      _completions[habit.id] = set;
      for (var back = 1; back <= 9; back++) {
        final day = addDays(today, -back);
        if ((i * 3 + back * 2) % 5 != 0) {
          set.add(dateKey(day));
        }
      }
    }
  }

  void addHabit({
    required String name,
    required IconData icon,
    required Color color,
  }) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return;
    final habit = Habit(
      id: 'h_${DateTime.now().microsecondsSinceEpoch}',
      name: trimmed,
      icon: icon,
      color: color,
    );
    _habits.add(habit);
    _completions[habit.id] = <String>{};
    notifyListeners();
  }

  void toggleDone(String habitId, DateTime date) {
    final set = _completions.putIfAbsent(habitId, () => <String>{});
    final key = dateKey(date);
    if (!set.remove(key)) {
      set.add(key);
    }
    notifyListeners();
  }

  void archiveHabit(String habitId, {required bool archived}) {
    final index = _habits.indexWhere((habit) => habit.id == habitId);
    if (index == -1) return;
    _habits[index].archived = archived;
    notifyListeners();
  }

  void deleteHabit(String habitId) {
    _habits.removeWhere((habit) => habit.id == habitId);
    _completions.remove(habitId);
    notifyListeners();
  }

  bool isDone(String habitId, DateTime date) {
    return _completions[habitId]?.contains(dateKey(date)) ?? false;
  }

  int completedOn(DateTime date) {
    var count = 0;
    for (final habit in activeHabits) {
      if (isDone(habit.id, date)) count++;
    }
    return count;
  }

  int currentStreak(String habitId) {
    final set = _completions[habitId];
    if (set == null || set.isEmpty) return 0;
    var day = dateOnly(DateTime.now());
    if (!set.contains(dateKey(day))) {
      day = addDays(day, -1);
    }
    var streak = 0;
    while (set.contains(dateKey(day))) {
      streak++;
      day = addDays(day, -1);
    }
    return streak;
  }

  int longestStreak(String habitId) {
    final set = _completions[habitId];
    if (set == null || set.isEmpty) return 0;
    final days = set.map((key) => dateOnly(DateTime.parse(key))).toList()..sort();
    var best = 1;
    var run = 1;
    for (var i = 1; i < days.length; i++) {
      final gap = daysBetween(days[i - 1], days[i]);
      if (gap == 1) {
        run++;
        if (run > best) best = run;
      } else if (gap > 1) {
        run = 1;
      }
    }
    return best;
  }

  int get totalCheckIns {
    var total = 0;
    for (final habit in activeHabits) {
      total += _completions[habit.id]?.length ?? 0;
    }
    return total;
  }

  int get bestActiveStreak {
    var best = 0;
    for (final habit in activeHabits) {
      final streak = longestStreak(habit.id);
      if (streak > best) best = streak;
    }
    return best;
  }
}
