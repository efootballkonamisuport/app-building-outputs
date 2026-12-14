import 'package:flutter/foundation.dart';

import '../data/seed_recipes.dart';
import '../models/recipe.dart';

class RecipeStore extends ChangeNotifier {
  RecipeStore({List<Recipe>? recipes}) : _recipes = recipes ?? seedRecipes();

  final List<Recipe> _recipes;
  String _query = '';
  String _category = 'All';

  List<Recipe> get recipes => List.unmodifiable(_recipes);
  String get query => _query;
  String get category => _category;

  List<String> get categories {
    final names = <String>{};
    for (final recipe in _recipes) {
      names.add(recipe.category);
    }
    return ['All', ...names];
  }

  List<Recipe> get visibleRecipes {
    final query = _query.trim().toLowerCase();
    return _recipes.where((recipe) {
      final matchesCategory =
          _category == 'All' || recipe.category == _category;
      final matchesQuery = query.isEmpty ||
          recipe.title.toLowerCase().contains(query) ||
          recipe.description.toLowerCase().contains(query) ||
          recipe.ingredients.any(
            (ingredient) => ingredient.toLowerCase().contains(query),
          );
      return matchesCategory && matchesQuery;
    }).toList();
  }

  List<Recipe> get favorites =>
      _recipes.where((recipe) => recipe.favorite).toList();

  Recipe? byId(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void setQuery(String value) {
    if (_query == value) {
      return;
    }
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) {
      return;
    }
    _category = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final recipe = byId(id);
    if (recipe == null) {
      return;
    }
    recipe.favorite = !recipe.favorite;
    notifyListeners();
  }

  void addRecipe(Recipe recipe) {
    _recipes.insert(0, recipe);
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
