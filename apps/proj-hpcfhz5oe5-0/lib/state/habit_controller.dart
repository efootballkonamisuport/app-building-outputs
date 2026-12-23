import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/habit.dart';
import '../utils/date_helpers.dart';

class DayProgress {
  const DayProgress({
    required this.date,
    required this.scheduled,
    required this.completed,
  });

  final DateTime date;
  final int scheduled;
  final int completed;

  double get ratio => scheduled == 0 ? 0 : completed / scheduled;
}

class HabitRepository {
  static const String _storageKey = 'habit_tracker_state_v1';

  Future<Map<String, dynamic>?> load() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_storageKey);
    if (raw == null) {
      return null;
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map) {
      throw const FormatException('Stored habit data is not an object.');
    }
    return Map<String, dynamic>.from(decoded);
  }

  Future<void> save(Map<String, dynamic> data) async {
    final preferences = await SharedPreferences.getInstance();
    final saved = await preferences.setString(_storageKey, jsonEncode(data));
    if (!saved) {
      throw StateError('Could not save habit data.');
    }
  }
}

class HabitController extends ChangeNotifier {
  HabitController({HabitRepository? repository})
      : _repository = repository ?? HabitRepository();

  final HabitRepository _repository;
  final List<Habit> _habits = <Habit>[];
  final Set<String> _completed = <String>{};

  ThemeMode _themeMode = ThemeMode.system;
  bool _hapticsEnabled = true;
  bool _loading = true;
  Object? _loadError;
  bool _disposed = false;
  int _idCounter = 0;

  List<Habit> get habits => List<Habit>.unmodifiable(_habits);
  ThemeMode get themeMode => _themeMode;
  bool get hapticsEnabled => _hapticsEnabled;
  bool get isLoading => _loading;
  Object? get loadError => _loadError;
  DateTime get today => dateOnly(DateTime.now());
  int get totalCompletions => _completed.length;

  Future<void> load() async {
    _loading = true;
    _loadError = null;
    _notify();

    try {
      final data = await _repository.load();
      if (data == null) {
        _seedSamples(DateTime.now());
        _themeMode = ThemeMode.system;
        _hapticsEnabled = true;
        _loading = false;
        _notify();
        await _persist();
      } else {
        _restore(data);
        _loading = false;
        _notify();
      }
    } catch (error) {
      _loadError = error;
      _loading = false;
      _notify();
    }
  }

  Future<void> saveHabit(Habit habit) async {
    final index = _habits.indexWhere((item) => item.id == habit.id);
    if (index == -1) {
      _habits.add(habit);
    } else {
      _habits[index] = habit;
    }
    _notify();
    await _persist();
  }

  String newHabitId() {
    _idCounter++;
    return 'habit-${DateTime.now().microsecondsSinceEpoch}-$_idCounter';
  }

  Future<void> toggleHabit(String habitId, {DateTime? date}) async {
    final habit = _habitById(habitId);
    if (habit == null) {
      return;
    }
    final day = dateOnly(date ?? DateTime.now());
    if (!isScheduledOn(habit, day)) {
      return;
    }
    final key = _completionKey(habitId, day);
    if (!_completed.remove(key)) {
      _completed.add(key);
    }
    _notify();
    await _persist();
  }

  Future<void> deleteHabit(String habitId) async {
    _habits.removeWhere((habit) => habit.id == habitId);
    _completed.removeWhere((key) => key.startsWith('$habitId|'));
    _notify();
    await _persist();
  }

  Future<void> resetHabitData() async {
    _loadError = null;
    _loading = false;
    _seedSamples(DateTime.now());
    _notify();
    await _persist();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) {
      return;
    }
    _themeMode = mode;
    _notify();
    await _persist();
  }

  Future<void> setHapticsEnabled(bool value) async {
    if (_hapticsEnabled == value) {
      return;
    }
    _hapticsEnabled = value;
    _notify();
    await _persist();
  }

  Habit? _habitById(String id) {
    for (final habit in _habits) {
      if (habit.id == id) {
        return habit;
      }
    }
    return null;
  }

  String _completionKey(String habitId, DateTime date) => '$habitId|${dateKey(date)}';

  bool isCompletedOn(Habit habit, DateTime date) =>
      _completed.contains(_completionKey(habit.id, date));

  bool isScheduledOn(Habit habit, DateTime date) {
    final day = dateOnly(date);
    return !day.isBefore(habit.createdAt) && habit.days.contains(day.weekday);
  }

  List<Habit> get todayHabits {
    final day = today;
    final scheduled = _habits.where((habit) => isScheduledOn(habit, day)).toList();
    final indexed = scheduled.asMap().entries.toList();
    indexed.sort((a, b) {
      final bySlot = a.value.timeSlot.index.compareTo(b.value.timeSlot.index);
      if (bySlot != 0) {
        return bySlot;
      }
      return a.key.compareTo(b.key);
    });
    return indexed.map((entry) => entry.value).toList();
  }

  DayProgress dayProgress(DateTime date) {
    final day = dateOnly(date);
    var scheduled = 0;
    var completed = 0;
    for (final habit in _habits) {
      if (isScheduledOn(habit, day)) {
        scheduled++;
        if (_completed.contains(_completionKey(habit.id, day))) {
          completed++;
        }
      }
    }
    return DayProgress(date: day, scheduled: scheduled, completed: completed);
  }

  List<DayProgress> recentDays(int count) {
    final end = today;
    return List<DayProgress>.generate(
      count,
      (index) => dayProgress(addDays(end, index - (count - 1))),
    );
  }

  int scheduledCountOn(DateTime date) => dayProgress(date).scheduled;

  int completedCountOn(DateTime date) => dayProgress(date).completed;

  bool get allTodayDone {
    final progress = dayProgress(today);
    return progress.scheduled > 0 && progress.completed == progress.scheduled;
  }

  int currentStreak(Habit habit, {DateTime? now}) {
    var cursor = dateOnly(now ?? DateTime.now());
    if (isScheduledOn(habit, cursor) && !isCompletedOn(habit, cursor)) {
      cursor = addDays(cursor, -1);
    }
    var streak = 0;
    var guard = 0;
    while (!cursor.isBefore(habit.createdAt) && guard < 3700) {
      if (isScheduledOn(habit, cursor)) {
        if (isCompletedOn(habit, cursor)) {
          streak++;
        } else {
          break;
        }
      }
      cursor = addDays(cursor, -1);
      guard++;
    }
    return streak;
  }

  int longestStreak(Habit habit, {DateTime? now}) {
    final end = dateOnly(now ?? DateTime.now());
    var cursor = habit.createdAt;
    var current = 0;
    var best = 0;
    var guard = 0;
    while (!cursor.isAfter(end) && guard < 3700) {
      if (isScheduledOn(habit, cursor)) {
        if (isCompletedOn(habit, cursor)) {
          current++;
          if (current > best) {
            best = current;
          }
        } else {
          current = 0;
        }
      }
      cursor = addDays(cursor, 1);
      guard++;
    }
    return best;
  }

  double completionRateFor(Habit habit, {DateTime? now}) {
    final end = dateOnly(now ?? DateTime.now());
    var cursor = habit.createdAt;
    var scheduled = 0;
    var completed = 0;
    var guard = 0;
    while (!cursor.isAfter(end) && guard < 3700) {
      if (isScheduledOn(habit, cursor)) {
        scheduled++;
        if (isCompletedOn(habit, cursor)) {
          completed++;
        }
      }
      cursor = addDays(cursor, 1);
      guard++;
    }
    return scheduled == 0 ? 0 : completed / scheduled;
  }

  int get bestCurrentStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = currentStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  int get longestEverStreak {
    var best = 0;
    for (final habit in _habits) {
      final streak = longestStreak(habit);
      if (streak > best) {
        best = streak;
      }
    }
    return best;
  }

  double get overallCompletionRate {
    var scheduled = 0;
    var completed = 0;
    final end = today;
    for (final habit in _habits) {
      var cursor = habit.createdAt;
      var guard = 0;
      while (!cursor.isAfter(end) && guard < 3700) {
        if (isScheduledOn(habit, cursor)) {
          scheduled++;
          if (isCompletedOn(habit, cursor)) {
            completed++;
          }
        }
        cursor = addDays(cursor, 1);
        guard++;
      }
    }
    return scheduled == 0 ? 0 : completed / scheduled;
  }

  List<Habit> get topHabits {
    final sorted = List<Habit>.from(_habits);
    sorted.sort((a, b) {
      final byRate = completionRateFor(b).compareTo(completionRateFor(a));
      if (byRate != 0) {
        return byRate;
      }
      return currentStreak(b).compareTo(currentStreak(a));
    });
    return sorted;
  }

  Map<String, dynamic> _toJson() => <String, dynamic>{
        'version': 1,
        'habits': _habits.map((habit) => habit.toJson()).toList(),
        'completions': _completed.toList(),
        'themeMode': _themeMode.name,
        'hapticsEnabled': _hapticsEnabled,
      };

  void _restore(Map<String, dynamic> data) {
    _habits.clear();
    _completed.clear();

    final rawHabits = data['habits'];
    if (rawHabits is List) {
      for (final item in rawHabits) {
        if (item is Map) {
          final habit = Habit.fromJson(Map<String, dynamic>.from(item));
          if (habit.name.trim().isNotEmpty) {
            _habits.add(habit);
          }
        }
      }
    }

    final rawCompletions = data['completions'];
    if (rawCompletions is List) {
      for (final item in rawCompletions) {
        if (item is String) {
          _completed.add(item);
        }
      }
    }

    final rawTheme = data['themeMode'];
    _themeMode = ThemeMode.values.firstWhere(
      (mode) => mode.name == rawTheme,
      orElse: () => ThemeMode.system,
    );
    final rawHaptics = data['hapticsEnabled'];
    _hapticsEnabled = rawHaptics is bool ? rawHaptics : true;
  }

  Future<void> _persist() async {
    try {
      await _repository.save(_toJson());
    } catch (_) {
      // The app remains fully usable in memory if a device write fails.
    }
  }

  void _seedSamples(DateTime now) {
    final todayDate = dateOnly(now);
    final created = addDays(todayDate, -27);
    const allDays = <int>[
      DateTime.monday,
      DateTime.tuesday,
      DateTime.wednesday,
      DateTime.thursday,
      DateTime.friday,
      DateTime.saturday,
      DateTime.sunday,
    ];

    _habits
      ..clear()
      ..addAll(<Habit>[
        Habit(
          id: 'sample-water',
          name: 'شرب 8 أكواب ماء',
          iconIndex: 0,
          colorIndex: 1,
          timeSlot: HabitTimeSlot.anytime,
          days: allDays,
          createdAt: created,
        ),
        Habit(
          id: 'sample-read',
          name: 'قراءة 10 صفحات',
          iconIndex: 1,
          colorIndex: 2,
          timeSlot: HabitTimeSlot.morning,
          days: allDays,
          createdAt: created,
        ),
        Habit(
          id: 'sample-walk',
          name: 'المشي 30 دقيقة',
          iconIndex: 2,
          colorIndex: 0,
          timeSlot: HabitTimeSlot.morning,
          days: allDays,
          createdAt: created,
        ),
        Habit(
          id: 'sample-stretch',
          name: 'تمارين الإطالة',
          iconIndex: 3,
          colorIndex: 3,
          timeSlot: HabitTimeSlot.evening,
          days: allDays,
          createdAt: created,
        ),
        Habit(
          id: 'sample-sleep',
          name: 'النوم قبل 11',
          iconIndex: 4,
          colorIndex: 5,
          timeSlot: HabitTimeSlot.evening,
          days: allDays,
          createdAt: created,
        ),
      ]);

    _completed.clear();
    const seeds = <_SeedSpec>[
      _SeedSpec(id: 'sample-water', doneToday: true, prefix: 25, pattern: 0),
      _SeedSpec(id: 'sample-read', doneToday: true, prefix: 13, pattern: 1),
      _SeedSpec(id: 'sample-walk', doneToday: true, prefix: 6, pattern: 2),
      _SeedSpec(id: 'sample-stretch', doneToday: false, prefix: 3, pattern: 3),
      _SeedSpec(id: 'sample-sleep', doneToday: false, prefix: 6, pattern: 4),
    ];

    for (final seed in seeds) {
      for (var offset = 0; offset < 28; offset++) {
        if (_seedDone(seed, offset)) {
          _completed.add(_completionKey(seed.id, addDays(todayDate, -offset)));
        }
      }
    }
  }

  bool _seedDone(_SeedSpec seed, int offset) {
    if (seed.doneToday) {
      if (offset < seed.prefix) {
        return true;
      }
      if (offset == seed.prefix) {
        return false;
      }
    } else {
      if (offset == 0) {
        return false;
      }
      if (offset <= seed.prefix) {
        return true;
      }
      if (offset == seed.prefix + 1) {
        return false;
      }
    }
    return ((offset * 7 + seed.pattern * 5) % 11) < 6;
  }

  void _notify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

class _SeedSpec {
  const _SeedSpec({
    required this.id,
    required this.doneToday,
    required this.prefix,
    required this.pattern,
  });

  final String id;
  final bool doneToday;
  final int prefix;
  final int pattern;
}
