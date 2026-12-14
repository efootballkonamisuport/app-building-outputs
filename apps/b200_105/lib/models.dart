class WorkoutSet {
  WorkoutSet({required this.reps, this.completed = false});

  int reps;
  bool completed;

  WorkoutSet copy() => WorkoutSet(reps: reps, completed: completed);
}

class WorkoutExercise {
  WorkoutExercise({required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? <WorkoutSet>[];

  final String name;
  final List<WorkoutSet> sets;

  int get completedSetCount => sets.where((set) => set.completed).length;

  int get totalReps => sets.fold<int>(0, (total, set) => total + set.reps);

  int get completedReps => sets
      .where((set) => set.completed)
      .fold<int>(0, (total, set) => total + set.reps);
}

class CompletedWorkout {
  CompletedWorkout({
    required this.name,
    required this.completedAt,
    required this.exercises,
  });

  final String name;
  final DateTime completedAt;
  final List<WorkoutExercise> exercises;

  int get setCount =>
      exercises.fold<int>(0, (total, exercise) => total + exercise.sets.length);

  int get completedSetCount => exercises.fold<int>(
        0,
        (total, exercise) => total + exercise.completedSetCount,
      );

  int get totalReps =>
      exercises.fold<int>(0, (total, exercise) => total + exercise.totalReps);
}
