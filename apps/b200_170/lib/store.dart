import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutStore extends ChangeNotifier {
  WorkoutStore() {
    _seed();
  }

  final List<Exercise> _exercises = <Exercise>[];
  final List<WorkoutSession> _history = <WorkoutSession>[];
  int _counter = 0;

  List<Exercise> get exercises => List<Exercise>.unmodifiable(_exercises);
  List<WorkoutSession> get history =>
      List<WorkoutSession>.unmodifiable(_history);

  bool get isEmpty => _exercises.isEmpty;

  int get totalSets =>
      _exercises.fold<int>(0, (sum, item) => sum + item.totalSets);
  int get totalReps =>
      _exercises.fold<int>(0, (sum, item) => sum + item.totalReps);
  int get completedSets =>
      _exercises.fold<int>(0, (sum, item) => sum + item.completedSets);
  double get totalVolume =>
      _exercises.fold<double>(0, (sum, item) => sum + item.totalVolume);

  String _nextId() => 'entity-${_counter++}';

  Exercise? exerciseById(String id) {
    for (final exercise in _exercises) {
      if (exercise.id == id) {
        return exercise;
      }
    }
    return null;
  }

  void _seed() {
    _exercises
      ..add(
        Exercise(
          id: _nextId(),
          name: 'Bench Press',
          sets: <WorkoutSet>[
            WorkoutSet(weight: 60, reps: 8, completed: true),
            WorkoutSet(weight: 70, reps: 6, completed: true),
            WorkoutSet(weight: 80, reps: 4),
          ],
        ),
      )
      ..add(
        Exercise(
          id: _nextId(),
          name: 'Back Squat',
          sets: <WorkoutSet>[
            WorkoutSet(weight: 85, reps: 5, completed: true),
            WorkoutSet(weight: 95, reps: 5),
          ],
        ),
      )
      ..add(
        Exercise(
          id: _nextId(),
          name: 'Deadlift',
          sets: <WorkoutSet>[
            WorkoutSet(weight: 100, reps: 5),
          ],
        ),
      );
  }

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _exercises.add(Exercise(id: _nextId(), name: trimmed));
    notifyListeners();
  }

  void renameExercise(String id, String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final exercise = exerciseById(id);
    if (exercise == null) {
      return;
    }
    exercise.name = trimmed;
    notifyListeners();
  }

  void removeExercise(String id) {
    _exercises.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  void addSet(
    String exerciseId, {
    required double weight,
    required int reps,
  }) {
    final exercise = exerciseById(exerciseId);
    if (exercise == null) {
      return;
    }
    exercise.sets.add(WorkoutSet(weight: weight, reps: reps));
    notifyListeners();
  }

  void updateSet(
    String exerciseId,
    int index, {
    required double weight,
    required int reps,
  }) {
    final exercise = exerciseById(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) {
      return;
    }
    exercise.sets[index]
      ..weight = weight
      ..reps = reps;
    notifyListeners();
  }

  void toggleSet(String exerciseId, int index) {
    final exercise = exerciseById(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) {
      return;
    }
    final workoutSet = exercise.sets[index];
    workoutSet.completed = !workoutSet.completed;
    notifyListeners();
  }

  void removeSet(String exerciseId, int index) {
    final exercise = exerciseById(exerciseId);
    if (exercise == null || index < 0 || index >= exercise.sets.length) {
      return;
    }
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void finishWorkout() {
    if (_exercises.isEmpty) {
      return;
    }
    final archived = _exercises.map((exercise) {
      return Exercise(
        id: exercise.id,
        name: exercise.name,
        sets: exercise.sets.map((item) {
          return WorkoutSet(
            weight: item.weight,
            reps: item.reps,
            completed: item.completed,
          );
        }).toList(),
      );
    }).toList();
    _history.insert(
      0,
      WorkoutSession(id: _nextId(), date: DateTime.now(), exercises: archived),
    );
    _exercises.clear();
    notifyListeners();
  }

  void discardWorkout() {
    if (_exercises.isEmpty) {
      return;
    }
    _exercises.clear();
    notifyListeners();
  }
}
