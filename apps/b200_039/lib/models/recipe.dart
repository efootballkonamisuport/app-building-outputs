class Recipe {
  const Recipe({
    required this.id,
    required this.name,
    required this.emoji,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.description,
    required this.ingredients,
    required this.steps,
  });

  final String id;
  final String name;
  final String emoji;
  final String category;
  final int minutes;
  final int servings;
  final String description;
  final List<String> ingredients;
  final List<String> steps;
}
