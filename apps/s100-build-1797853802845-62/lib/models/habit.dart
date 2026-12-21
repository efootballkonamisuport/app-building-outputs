class Habit {
  Habit({
    required this.id,
    required this.name,
    required this.emoji,
    Set<int>? done,
  }) : done = done ?? <int>{};

  final String id;
  String name;
  String emoji;
  final Set<int> done;

  Habit snapshot() => Habit(
        id: id,
        name: name,
        emoji: emoji,
        done: <int>{...done},
      );
}
