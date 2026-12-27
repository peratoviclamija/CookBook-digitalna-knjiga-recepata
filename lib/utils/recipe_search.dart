import '../models/recipe.dart';

class RecipeSearch {
  /// Filtrira listu recepata prema unesenom tekstu u nazivu (case-insensitive).
  static List<Recipe> filterByName(List<Recipe> recipes, String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) {
      return recipes;
    }

    return recipes
        .where((recipe) => recipe.name.toLowerCase().contains(trimmed))
        .toList();
  }
}