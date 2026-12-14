class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    this.doneToday = false,
    this.streak = 0,
  });

  final String id;
  final String name;
  final String emoji;
  bool doneToday;
  int streak;
}
