class Recipe {
  Recipe({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.minutes,
    required this.servings,
    required this.ingredients,
    required this.steps,
    this.emoji = '🍽️',
    this.favorite = false,
  });

  final String id;
  final String title;
  final String description;
  final String category;
  final int minutes;
  final int servings;
  final List<String> ingredients;
  final List<String> steps;
  final String emoji;
  bool favorite;

  int get ingredientCount => ingredients.length;
  int get stepCount => steps.length;
}
