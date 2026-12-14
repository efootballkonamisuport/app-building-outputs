import 'package:flutter/foundation.dart';

import 'models.dart';

class WorkoutController extends ChangeNotifier {
  final List<WorkoutExercise> _activeExercises = <WorkoutExercise>[];
  final List<CompletedWorkout> _history = <CompletedWorkout>[];

  List<WorkoutExercise> get activeExercises =>
      List<WorkoutExercise>.unmodifiable(_activeExercises);

  List<CompletedWorkout> get history =>
      List<CompletedWorkout>.unmodifiable(_history);

  String get workoutName => "Today's Workout";

  int get exerciseCount => _activeExercises.length;

  int get setCount => _activeExercises.fold<int>(
      0, (total, exercise) => total + exercise.sets.length);

  int get completedSetCount => _activeExercises.fold<int>(
        0,
        (total, exercise) => total + exercise.completedSetCount,
      );

  int get totalReps => _activeExercises.fold<int>(
      0, (total, exercise) => total + exercise.totalReps);

  int get completedReps => _activeExercises.fold<int>(
        0,
        (total, exercise) => total + exercise.completedReps,
      );

  bool get hasLoggedSets => setCount > 0;

  void addExercise(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return;
    }
    _activeExercises.add(WorkoutExercise(name: trimmed));
    notifyListeners();
  }

  void removeExercise(WorkoutExercise exercise) {
    if (_activeExercises.remove(exercise)) {
      notifyListeners();
    }
  }

  void addSet(WorkoutExercise exercise, int reps) {
    if (!_activeExercises.contains(exercise) || reps < 1) {
      return;
    }
    exercise.sets.add(WorkoutSet(reps: reps));
    notifyListeners();
  }

  void updateSetReps(WorkoutExercise exercise, int index, int reps) {
    if (!_activeExercises.contains(exercise) ||
        index < 0 ||
        index >= exercise.sets.length ||
        reps < 1) {
      return;
    }
    exercise.sets[index].reps = reps;
    notifyListeners();
  }

  void toggleSet(WorkoutExercise exercise, int index) {
    if (!_activeExercises.contains(exercise) ||
        index < 0 ||
        index >= exercise.sets.length) {
      return;
    }
    exercise.sets[index].completed = !exercise.sets[index].completed;
    notifyListeners();
  }

  void removeSet(WorkoutExercise exercise, int index) {
    if (!_activeExercises.contains(exercise) ||
        index < 0 ||
        index >= exercise.sets.length) {
      return;
    }
    exercise.sets.removeAt(index);
    notifyListeners();
  }

  void clearWorkout() {
    if (_activeExercises.isEmpty) {
      return;
    }
    _activeExercises.clear();
    notifyListeners();
  }

  void finishWorkout() {
    final completedExercises = _activeExercises
        .where((exercise) => exercise.sets.isNotEmpty)
        .map(
          (exercise) => WorkoutExercise(
            name: exercise.name,
            sets: exercise.sets.map((set) => set.copy()).toList(),
          ),
        )
        .toList();

    if (completedExercises.isEmpty) {
      return;
    }

    _history.insert(
      0,
      CompletedWorkout(
        name: workoutName,
        completedAt: DateTime.now(),
        exercises: completedExercises,
      ),
    );
    _activeExercises.clear();
    notifyListeners();
  }

  void removeHistory(CompletedWorkout workout) {
    if (_history.remove(workout)) {
      notifyListeners();
    }
  }

  void clearHistory() {
    if (_history.isEmpty) {
      return;
    }
    _history.clear();
    notifyListeners();
  }
}
