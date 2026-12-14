class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.category,
    required this.emoji,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.favorite = false,
  });

  final String id;
  final String title;
  final String category;
  final String emoji;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  bool favorite;
}
