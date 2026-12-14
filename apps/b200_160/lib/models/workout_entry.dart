class WorkoutEntry {
  WorkoutEntry({
    required this.id,
    required this.name,
    required this.sets,
    required this.reps,
    this.weight = 0,
    this.completed = false,
  });

  final String id;
  final String name;
  final int sets;
  final int reps;
  final double weight;
  bool completed;

  int get totalReps => sets * reps;

  double get volume => totalReps * weight;

  bool get hasWeight => weight > 0;
}
