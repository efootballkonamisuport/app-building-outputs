class WorkoutSet {
  WorkoutSet({this.weight = 0, this.reps = 0, this.completed = false});

  double weight;
  int reps;
  bool completed;

  double get volume => weight * reps;
}

class Exercise {
  Exercise({required this.id, required this.name, List<WorkoutSet>? sets})
      : sets = sets ?? <WorkoutSet>[];

  final String id;
  String name;
  final List<WorkoutSet> sets;

  int get totalSets => sets.length;
  int get totalReps => sets.fold<int>(0, (sum, item) => sum + item.reps);
  double get totalVolume =>
      sets.fold<double>(0, (sum, item) => sum + item.volume);
  int get completedSets => sets.where((item) => item.completed).length;
}

class WorkoutSession {
  WorkoutSession({
    required this.id,
    required this.date,
    required this.exercises,
  });

  final String id;
  final DateTime date;
  final List<Exercise> exercises;

  int get totalSets =>
      exercises.fold<int>(0, (sum, item) => sum + item.totalSets);
  int get totalReps =>
      exercises.fold<int>(0, (sum, item) => sum + item.totalReps);
  double get totalVolume =>
      exercises.fold<double>(0, (sum, item) => sum + item.totalVolume);
}

String formatWeight(double value) {
  if (value == value.roundToDouble()) {
    return value.toStringAsFixed(0);
  }
  return value.toStringAsFixed(1);
}

String formatDate(DateTime date) {
  String two(int value) => value.toString().padLeft(2, '0');
  return '${date.year}-${two(date.month)}-${two(date.day)} '
      '${two(date.hour)}:${two(date.minute)}';
}
