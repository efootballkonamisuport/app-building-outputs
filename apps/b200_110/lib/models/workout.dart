class ExerciseSet {
  const ExerciseSet({required this.reps, required this.weight});

  final int reps;
  final double weight;
}

class WorkoutEntry {
  WorkoutEntry({
    required this.id,
    required this.exercise,
    required this.performedAt,
    List<ExerciseSet>? sets,
  }) : sets = List<ExerciseSet>.of(sets ?? const <ExerciseSet>[]);

  final String id;
  final String exercise;
  final DateTime performedAt;
  final List<ExerciseSet> sets;

  int get totalReps => sets.fold(0, (sum, item) => sum + item.reps);

  double get totalVolume =>
      sets.fold(0.0, (sum, item) => sum + item.reps * item.weight);

  double get heaviestWeight =>
      sets.fold(0.0, (best, item) => item.weight > best ? item.weight : best);
}
