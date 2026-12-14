import 'package:flutter/foundation.dart';

import '../models/workout.dart';

class WorkoutStore extends ChangeNotifier {
  final List<WorkoutEntry> _entries = <WorkoutEntry>[];
  int _nextId = 0;

  List<WorkoutEntry> get entries =>
      List<WorkoutEntry>.unmodifiable(_entries);

  int get totalWorkouts => _entries.length;

  int get totalSets =>
      _entries.fold(0, (sum, entry) => sum + entry.sets.length);

  int get totalReps =>
      _entries.fold(0, (sum, entry) => sum + entry.totalReps);

  double get totalVolume =>
      _entries.fold(0.0, (sum, entry) => sum + entry.totalVolume);

  void addWorkout({
    required String exercise,
    required int sets,
    required int reps,
    double weight = 0,
  }) {
    final String name = exercise.trim();
    if (name.isEmpty || sets <= 0 || reps <= 0) return;

    final double safeWeight = weight < 0 ? 0 : weight;
    _entries.insert(
      0,
      WorkoutEntry(
        id: 'w${_nextId++}',
        exercise: name,
        performedAt: DateTime.now(),
        sets: List<ExerciseSet>.generate(
          sets,
          (_) => ExerciseSet(reps: reps, weight: safeWeight),
          growable: true,
        ),
      ),
    );
    notifyListeners();
  }

  void addSet(String entryId, {required int reps, double weight = 0}) {
    if (reps <= 0) return;
    final int index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index == -1) return;
    _entries[index].sets.add(
      ExerciseSet(reps: reps, weight: weight < 0 ? 0 : weight),
    );
    notifyListeners();
  }

  void removeLastSet(String entryId) {
    final int index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index == -1 || _entries[index].sets.isEmpty) return;
    _entries[index].sets.removeLast();
    notifyListeners();
  }

  void removeWorkout(String entryId) {
    final int index = _entries.indexWhere((entry) => entry.id == entryId);
    if (index == -1) return;
    _entries.removeAt(index);
    notifyListeners();
  }

  void clear() {
    if (_entries.isEmpty) return;
    _entries.clear();
    notifyListeners();
  }
}
