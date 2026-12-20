import 'package:flutter/foundation.dart';

String dateKey(DateTime date) {
  final DateTime day = DateTime(date.year, date.month, date.day);
  final String month = day.month.toString().padLeft(2, '0');
  final String dayPart = day.day.toString().padLeft(2, '0');
  return '${day.year}-$month-$dayPart';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

class Habit {
  Habit({
    required this.id,
    required this.title,
    required this.emoji,
    required this.accent,
    required DateTime createdAt,
    Set<String>? completed,
  })  : createdAt = dateOnly(createdAt),
        _completed = completed ?? <String>{};

  final String id;
  final String title;
  final String emoji;
  final int accent;
  final DateTime createdAt;
  final Set<String> _completed;

  Set<String> get completedDates => Set<String>.unmodifiable(_completed);

  int get totalCompletions => _completed.length;

  bool isDone(DateTime day) => _completed.contains(dateKey(day));

  void setDone(DateTime day, bool done) {
    final String key = dateKey(day);
    if (done) {
      _completed.add(key);
    } else {
      _completed.remove(key);
    }
  }

  int streak(DateTime today) {
    DateTime cursor = dateOnly(today);
    if (!isDone(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    int count = 0;
    while (isDone(cursor)) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }

  List<DateTime> lastDays(DateTime today, int count) {
    final DateTime end = dateOnly(today);
    return List<DateTime>.generate(
      count,
      (index) => end.subtract(Duration(days: count - 1 - index)),
    );
  }

  int completionsInLastDays(DateTime today, int count) {
    return lastDays(today, count).where(isDone).length;
  }

  Habit copyWith({String? title, String? emoji, int? accent}) {
    return Habit(
      id: id,
      title: title ?? this.title,
      emoji: emoji ?? this.emoji,
      accent: accent ?? this.accent,
      createdAt: createdAt,
      completed: Set<String>.of(_completed),
    );
  }
}

class HabitStore extends ChangeNotifier {
  HabitStore({List<Habit>? habits, int? nextId})
      : _habits = habits ?? <Habit>[],
        _nextId = nextId ?? (habits?.length ?? 0) + 1;

  factory HabitStore.seeded({DateTime? today}) {
    final DateTime base = dateOnly(today ?? DateTime.now());
    const List<(String, String, int, List<int>)> seeds =
        <(String, String, int, List<int>)>[
      ('Drink water', '💧', 0, <int>[0, 1, 2, 3, 5]),
      ('Read ten minutes', '📖', 1, <int>[0, 2, 4, 6]),
      ('Move your body', '🏃', 2, <int>[1, 3, 5]),
      ('Tidy up', '🧹', 3, <int>[0, 1]),
      ('No screens after ten', '🌙', 4, <int>[2]),
    ];
    final List<Habit> habits = <Habit>[];
    for (int index = 0; index < seeds.length; index += 1) {
      final (String title, String emoji, int accent, List<int> offsets) =
          seeds[index];
      habits.add(
        Habit(
          id: 'habit-${index + 1}',
          title: title,
          emoji: emoji,
          accent: accent,
          createdAt: base.subtract(const Duration(days: 21)),
          completed: offsets
              .map((offset) => dateKey(base.subtract(Duration(days: offset))))
              .toSet(),
        ),
      );
    }
    return HabitStore(habits: habits, nextId: habits.length + 1);
  }

  final List<Habit> _habits;
  int _nextId;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  bool get isEmpty => _habits.isEmpty;

  int get totalHabits => _habits.length;

  int get completedToday {
    final DateTime now = DateTime.now();
    return _habits.where((habit) => habit.isDone(now)).length;
  }

  bool get anyDoneToday => completedToday > 0;

  double get todayProgress =>
      _habits.isEmpty ? 0 : completedToday / _habits.length;

  int get totalCheckIns =>
      _habits.fold(0, (sum, habit) => sum + habit.totalCompletions);

  int get bestStreak {
    final DateTime now = DateTime.now();
    int best = 0;
    for (final Habit habit in _habits) {
      final int current = habit.streak(now);
      if (current > best) {
        best = current;
      }
    }
    return best;
  }

  int completionsInLastDays(int days, {DateTime? today}) {
    final DateTime base = today ?? DateTime.now();
    return _habits.fold(
      0,
      (sum, habit) => sum + habit.completionsInLastDays(base, days),
    );
  }

  double completionRateForLastDays(int days, {DateTime? today}) {
    if (_habits.isEmpty) {
      return 0;
    }
    final int possible = _habits.length * days;
    return completionsInLastDays(days, today: today) / possible;
  }

  Habit addHabit({
    required String title,
    required String emoji,
    required int accent,
  }) {
    final Habit habit = Habit(
      id: 'habit-${_nextId++}',
      title: title,
      emoji: emoji,
      accent: accent,
      createdAt: DateTime.now(),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  void updateHabit(
    String id, {
    required String title,
    required String emoji,
    required int accent,
  }) {
    final int index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    _habits[index] = _habits[index].copyWith(
      title: title,
      emoji: emoji,
      accent: accent,
    );
    notifyListeners();
  }

  void deleteHabit(String id) {
    final int before = _habits.length;
    _habits.removeWhere((habit) => habit.id == id);
    if (_habits.length != before) {
      notifyListeners();
    }
  }

  void toggle(String id, {DateTime? day}) {
    final int index = _habits.indexWhere((habit) => habit.id == id);
    if (index < 0) {
      return;
    }
    final Habit habit = _habits[index];
    final DateTime target = day ?? DateTime.now();
    habit.setDone(target, !habit.isDone(target));
    notifyListeners();
  }

  void clearToday() {
    final DateTime now = DateTime.now();
    bool changed = false;
    for (final Habit habit in _habits) {
      if (habit.isDone(now)) {
        habit.setDone(now, false);
        changed = true;
      }
    }
    if (changed) {
      notifyListeners();
    }
  }
}
