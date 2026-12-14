class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.emoji,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.isFavorite = false,
  });

  final String id;
  final String title;
  final String emoji;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  bool isFavorite;
}
