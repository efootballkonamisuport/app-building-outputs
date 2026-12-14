import 'package:flutter/foundation.dart';

import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore() : _recipes = _seedRecipes();

  final List<Recipe> _recipes;
  int _nextId = 100;

  List<Recipe> get recipes => List.unmodifiable(_recipes);

  int get favoriteCount => _recipes.where((r) => r.isFavorite).length;

  List<Recipe> search(String query, {bool favoritesOnly = false}) {
    final q = query.trim().toLowerCase();
    return _recipes.where((recipe) {
      if (favoritesOnly && !recipe.isFavorite) return false;
      if (q.isEmpty) return true;
      final haystack = [
        recipe.title,
        ...recipe.ingredients,
      ].join(' ').toLowerCase();
      return haystack.contains(q);
    }).toList();
  }

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) return recipe;
    }
    return null;
  }

  void toggleFavorite(Recipe recipe) {
    recipe.isFavorite = !recipe.isFavorite;
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String emoji,
    required int minutes,
    required int servings,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.insert(
      0,
      Recipe(
        id: 'r${_nextId++}',
        title: title,
        emoji: emoji,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }

  void deleteRecipe(Recipe recipe) {
    _recipes.removeWhere((r) => r.id == recipe.id);
    notifyListeners();
  }

  static List<Recipe> _seedRecipes() {
    return [
      Recipe(
        id: 'r1',
        title: 'Creamy Tomato Pasta',
        emoji: '🍝',
        minutes: 25,
        servings: 4,
        ingredients: [
          '400 g spaghetti',
          '2 tbsp olive oil',
          '1 onion, finely chopped',
          '2 garlic cloves, minced',
          '400 g crushed tomatoes',
          '100 ml heavy cream',
          'A handful of basil',
          'Salt and black pepper',
        ],
        steps: [
          'Cook the spaghetti in salted water until al dente.',
          'Soften the onion in olive oil, then add the garlic.',
          'Pour in the tomatoes and simmer for 10 minutes.',
          'Stir in the cream and season to taste.',
          'Toss with the pasta and finish with torn basil.',
        ],
        isFavorite: true,
      ),
      Recipe(
        id: 'r2',
        title: 'Fluffy Banana Pancakes',
        emoji: '🥞',
        minutes: 20,
        servings: 3,
        ingredients: [
          '2 ripe bananas, mashed',
          '2 eggs',
          '120 g flour',
          '1 tsp baking powder',
          '120 ml milk',
          'Pinch of salt',
          'Butter for the pan',
        ],
        steps: [
          'Whisk the bananas with the eggs and milk.',
          'Fold in the flour, baking powder and salt.',
          'Rest the batter for 5 minutes.',
          'Cook small pancakes in butter until golden on both sides.',
          'Serve warm with maple syrup.',
        ],
      ),
      Recipe(
        id: 'r3',
        title: 'Roasted Veggie Bowl',
        emoji: '🥗',
        minutes: 35,
        servings: 2,
        ingredients: [
          '1 sweet potato, cubed',
          '1 courgette, sliced',
          '1 red pepper, chopped',
          '2 tbsp olive oil',
          '1 tsp smoked paprika',
          '150 g quinoa',
          '1 lemon',
          'Salt and pepper',
        ],
        steps: [
          'Heat the oven to 200°C.',
          'Toss the vegetables with oil and paprika.',
          'Roast for 25 minutes until tender.',
          'Cook the quinoa according to the packet.',
          'Combine everything and squeeze over the lemon.',
        ],
        isFavorite: true,
      ),
      Recipe(
        id: 'r4',
        title: 'Weeknight Chicken Curry',
        emoji: '🍛',
        minutes: 40,
        servings: 4,
        ingredients: [
          '500 g chicken thighs, diced',
          '1 onion, sliced',
          '2 tbsp curry paste',
          '400 ml coconut milk',
          '200 g spinach',
          '1 tbsp oil',
          'Steamed rice to serve',
        ],
        steps: [
          'Brown the chicken in oil and set aside.',
          'Cook the onion until soft, then stir in the curry paste.',
          'Return the chicken and add the coconut milk.',
          'Simmer for 20 minutes.',
          'Stir through the spinach and serve with rice.',
        ],
      ),
      Recipe(
        id: 'r5',
        title: 'Chocolate Mug Cake',
        emoji: '🍫',
        minutes: 5,
        servings: 1,
        ingredients: [
          '4 tbsp flour',
          '2 tbsp cocoa powder',
          '3 tbsp sugar',
          '3 tbsp milk',
          '2 tbsp melted butter',
          '1/4 tsp baking powder',
          'A few chocolate chips',
        ],
        steps: [
          'Mix the dry ingredients in a large mug.',
          'Stir in the milk and melted butter until smooth.',
          'Scatter the chocolate chips on top.',
          'Microwave for 60–90 seconds.',
          'Let it cool for a minute before eating.',
        ],
      ),
    ];
  }
}
