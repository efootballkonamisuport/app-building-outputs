import 'package:flutter/foundation.dart';

import '../models/workout_entry.dart';

class WorkoutLog extends ChangeNotifier {
  WorkoutLog() {
    _entries.addAll([
      WorkoutEntry(
        id: 'seed-1',
        name: 'Bench press',
        sets: 4,
        reps: 8,
        weight: 60,
      ),
      WorkoutEntry(
        id: 'seed-2',
        name: 'Back squat',
        sets: 5,
        reps: 5,
        weight: 80,
      ),
      WorkoutEntry(
        id: 'seed-3',
        name: 'Plank',
        sets: 3,
        reps: 1,
      ),
    ]);
  }

  final List<WorkoutEntry> _entries = [];

  List<WorkoutEntry> get entries => List.unmodifiable(_entries);

  bool get isEmpty => _entries.isEmpty;

  int get totalSets => _entries.fold(0, (sum, e) => sum + e.sets);

  int get totalReps => _entries.fold(0, (sum, e) => sum + e.totalReps);

  double get totalVolume => _entries.fold(0, (sum, e) => sum + e.volume);

  int get completedCount => _entries.where((e) => e.completed).length;

  int get exerciseCount => _entries.length;

  void add(WorkoutEntry entry) {
    _entries.insert(0, entry);
    notifyListeners();
  }

  void toggleCompleted(String id) {
    final entry = _entryById(id);
    if (entry == null) return;
    entry.completed = !entry.completed;
    notifyListeners();
  }

  void remove(String id) {
    _entries.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  void clearCompleted() {
    _entries.removeWhere((e) => e.completed);
    notifyListeners();
  }

  WorkoutEntry? _entryById(String id) {
    for (final entry in _entries) {
      if (entry.id == id) return entry;
    }
    return null;
  }
}
