import 'package:flutter/foundation.dart';

String dateKey(DateTime date) {
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '${date.year}-$month-$day';
}

DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdOn,
    Set<String>? completedDays,
  }) : completedDays = completedDays ?? <String>{};

  final String id;
  final String name;
  final String emoji;
  final String createdOn;
  final Set<String> completedDays;

  bool isActiveOn(DateTime day) => dateKey(day).compareTo(createdOn) >= 0;

  bool isCompletedOn(DateTime day) => completedDays.contains(dateKey(day));

  void toggle(DateTime day) {
    final key = dateKey(day);
    if (!completedDays.add(key)) {
      completedDays.remove(key);
    }
  }

  int streak({DateTime? asOf}) {
    var cursor = dateOnly(asOf ?? DateTime.now());
    if (!isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }
    var count = 0;
    while (isCompletedOn(cursor)) {
      count += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return count;
  }
}

class HabitTracker extends ChangeNotifier {
  HabitTracker({bool seed = true})
      : _selectedDate = dateOnly(DateTime.now()) {
    if (seed) {
      _seed();
    }
  }

  final List<Habit> _habits = <Habit>[];
  DateTime _selectedDate;
  int _nextId = 1;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);

  DateTime get selectedDate => _selectedDate;

  bool get isViewingToday => isSameDay(_selectedDate, DateTime.now());

  List<Habit> habitsFor(DateTime day) =>
      _habits.where((habit) => habit.isActiveOn(day)).toList(growable: false);

  int completedCountFor(DateTime day) =>
      habitsFor(day).where((habit) => habit.isCompletedOn(day)).length;

  bool isDayComplete(DateTime day) {
    final active = habitsFor(day);
    return active.isNotEmpty &&
        active.every((habit) => habit.isCompletedOn(day));
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final value = habit.streak();
      if (value > best) {
        best = value;
      }
    }
    return best;
  }

  Habit addHabit({required String name, required String emoji}) {
    final habit = Habit(
      id: 'habit-${_nextId++}',
      name: name,
      emoji: emoji,
      createdOn: dateKey(DateTime.now()),
    );
    _habits.add(habit);
    notifyListeners();
    return habit;
  }

  int removeHabit(String id) {
    final index = _habits.indexWhere((habit) => habit.id == id);
    if (index != -1) {
      _habits.removeAt(index);
      notifyListeners();
    }
    return index;
  }

  void restoreHabit(Habit habit, int index) {
    if (_habits.any((item) => item.id == habit.id)) {
      return;
    }
    final target = index < 0 || index > _habits.length ? _habits.length : index;
    _habits.insert(target, habit);
    notifyListeners();
  }

  void toggleHabit(String id, DateTime day) {
    final date = dateOnly(day);
    if (date.isAfter(dateOnly(DateTime.now()))) {
      return;
    }
    for (final habit in _habits) {
      if (habit.id == id && habit.isActiveOn(date)) {
        habit.toggle(date);
        notifyListeners();
        return;
      }
    }
  }

  void selectDate(DateTime date) {
    final today = dateOnly(DateTime.now());
    final next = dateOnly(date).isAfter(today) ? today : dateOnly(date);
    if (!isSameDay(next, _selectedDate)) {
      _selectedDate = next;
      notifyListeners();
    }
  }

  void shiftWeek(int weeks) {
    selectDate(_selectedDate.add(Duration(days: weeks * 7)));
  }

  void goToToday() => selectDate(DateTime.now());

  void _seed() {
    final today = dateOnly(DateTime.now());
    String daysAgo(int days) =>
        dateKey(today.subtract(Duration(days: days)));
    final createdOn = daysAgo(14);

    _habits.addAll(<Habit>[
      Habit(
        id: 'seed-water',
        name: 'Drink 8 glasses of water',
        emoji: '💧',
        createdOn: createdOn,
        completedDays: <String>{
          daysAgo(1),
          daysAgo(2),
          daysAgo(3),
          daysAgo(5),
        },
      ),
      Habit(
        id: 'seed-read',
        name: 'Read 20 minutes',
        emoji: '📚',
        createdOn: createdOn,
        completedDays: <String>{daysAgo(1), daysAgo(3)},
      ),
      Habit(
        id: 'seed-move',
        name: 'Move for 30 minutes',
        emoji: '🏃',
        createdOn: createdOn,
        completedDays: <String>{daysAgo(2), daysAgo(4)},
      ),
    ]);
  }
}
