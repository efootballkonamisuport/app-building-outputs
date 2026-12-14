import 'package:flutter/foundation.dart';

import '../data/sample_recipes.dart';
import '../models/recipe.dart';

class RecipeBox extends ChangeNotifier {
  RecipeBox({List<Recipe>? recipes})
      : _recipes = List<Recipe>.of(recipes ?? sampleRecipes);

  final List<Recipe> _recipes;
  final Set<String> _favoriteIds = <String>{};

  String _query = '';
  String _category = 'All';
  bool _favoritesOnly = false;

  List<String> get categories => <String>[
        'All',
        ...{for (final Recipe recipe in _recipes) recipe.category},
      ];

  List<Recipe> get visibleRecipes {
    final String query = _query.trim().toLowerCase();
    return _recipes.where((Recipe recipe) {
      final bool matchesQuery = query.isEmpty ||
          recipe.name.toLowerCase().contains(query) ||
          recipe.category.toLowerCase().contains(query) ||
          recipe.ingredients.any(
            (String item) => item.toLowerCase().contains(query),
          );
      final bool matchesCategory =
          _category == 'All' || recipe.category == _category;
      final bool matchesFavorites =
          !_favoritesOnly || _favoriteIds.contains(recipe.id);
      return matchesQuery && matchesCategory && matchesFavorites;
    }).toList(growable: false);
  }

  String get query => _query;
  String get category => _category;
  bool get favoritesOnly => _favoritesOnly;
  int get favoriteCount => _favoriteIds.length;

  bool isFavorite(String id) => _favoriteIds.contains(id);

  void toggleFavorite(String id) {
    if (!_favoriteIds.add(id)) {
      _favoriteIds.remove(id);
    }
    notifyListeners();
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

  void toggleFavoritesOnly() {
    _favoritesOnly = !_favoritesOnly;
    notifyListeners();
  }

  void clearFilters() {
    if (_query.isEmpty && _category == 'All' && !_favoritesOnly) {
      return;
    }
    _query = '';
    _category = 'All';
    _favoritesOnly = false;
    notifyListeners();
  }
}
