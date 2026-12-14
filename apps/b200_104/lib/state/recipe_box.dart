import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? recipes})
      : _recipes = List<Recipe>.of(recipes ?? sampleRecipes);

  final List<Recipe> _recipes;
  String _query = '';
  String _category = 'All';
  bool _favoritesOnly = false;
  int _nextId = 100;

  List<Recipe> get recipes => List<Recipe>.unmodifiable(_recipes);
  String get query => _query;
  String get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  int get totalCount => _recipes.length;
  int get favoriteCount => _recipes.where((r) => r.favorite).length;

  List<String> get categories {
    final set = <String>{'All'};
    for (final recipe in _recipes) {
      set.add(recipe.category);
    }
    return set.toList()..sort();
  }

  List<Recipe> get visibleRecipes {
    final needle = _query.trim().toLowerCase();
    final result = _recipes.where((recipe) {
      final matchesCategory =
          _category == 'All' || recipe.category == _category;
      final matchesFavorite = !_favoritesOnly || recipe.favorite;
      final matchesQuery = needle.isEmpty ||
          recipe.title.toLowerCase().contains(needle) ||
          recipe.category.toLowerCase().contains(needle) ||
          recipe.ingredients.any((item) => item.toLowerCase().contains(needle));
      return matchesCategory && matchesFavorite && matchesQuery;
    }).toList();
    result.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return result;
  }

  Recipe? findById(String id) {
    for (final recipe in _recipes) {
      if (recipe.id == id) {
        return recipe;
      }
    }
    return null;
  }

  void setQuery(String value) {
    if (_query == value) return;
    _query = value;
    notifyListeners();
  }

  void setCategory(String value) {
    if (_category == value) return;
    _category = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) return;
    _favoritesOnly = value;
    notifyListeners();
  }

  void toggleFavorite(String id) {
    final recipe = findById(id);
    if (recipe == null) return;
    recipe.favorite = !recipe.favorite;
    notifyListeners();
  }

  void addRecipe({
    required String title,
    required String category,
    required String emoji,
    required int minutes,
    required int servings,
    required List<String> ingredients,
    required List<String> steps,
  }) {
    _recipes.add(
      Recipe(
        id: 'local-${_nextId++}',
        title: title,
        category: category,
        emoji: emoji.isEmpty ? '\u{1F37D}' : emoji,
        minutes: minutes,
        servings: servings,
        ingredients: ingredients,
        steps: steps,
      ),
    );
    notifyListeners();
  }

  void removeRecipe(String id) {
    _recipes.removeWhere((recipe) => recipe.id == id);
    notifyListeners();
  }
}
