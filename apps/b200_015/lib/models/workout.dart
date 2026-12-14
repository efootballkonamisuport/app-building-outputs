class WorkoutSet {
  WorkoutSet({required this.reps, this.weight = 0, this.completed = false});

  int reps;
  double weight;
  bool completed;

  bool get hasWeight => weight > 0;
}

class Exercise {
  Exercise({required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? <WorkoutSet>[];

  final String name;
  final List<WorkoutSet> sets;

  int get completedSets => sets.where((set) => set.completed).length;
  int get totalReps => sets.fold(0, (sum, set) => sum + set.reps);
}

class WorkoutSession {
  WorkoutSession({
    required this.id,
    required this.name,
    required this.date,
    List<Exercise>? exercises,
  }) : exercises = exercises ?? <Exercise>[];

  final String id;
  final String name;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets => exercises.fold(0, (sum, e) => sum + e.sets.length);
  int get completedSets => exercises.fold(0, (sum, e) => sum + e.completedSets);
  int get totalReps => exercises.fold(0, (sum, e) => sum + e.totalReps);

  double get volume => exercises.fold(
        0.0,
        (sum, e) =>
            sum + e.sets.fold(0.0, (s, set) => s + set.reps * set.weight),
      );
}
