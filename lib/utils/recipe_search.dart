import '../models/recipe.dart';

class RecipeSearchResult {
  final Recipe recipe;
  final int matchedCount;
  final int totalSearched;
  final double matchPercentage; // pogođeni / traženi * 100

  const RecipeSearchResult({
    required this.recipe,
    required this.matchedCount,
    required this.totalSearched,
    required this.matchPercentage,
  });
}

class RecipeSearch {
  /// Filtrira listu recepata prema kategoriji i maksimalnom vremenu pripreme.
  static List<Recipe> applyFilters(
      List<Recipe> recipes, {
        String? category,
        int? maxPrepTime,
      }) {
    return recipes.where((recipe) {
      if (category != null &&
          category.isNotEmpty &&
          recipe.category.toLowerCase() != category.toLowerCase()) {
        return false;
      }
      if (maxPrepTime != null && recipe.prepTime > maxPrepTime) {
        return false;
      }
      return true;
    }).toList();
  }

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

  /// Pretvara unos tipa "jaja, brašno, mlijeko" u očišćenu listu sastojaka.
  static List<String> parseIngredients(String input) {
    return input
        .split(',')
        .map((s) => s.trim().toLowerCase())
        .where((s) => s.isNotEmpty)
        .toSet()
        .toList();
  }

  /// Pretražuje recepte po sastojcima i rangira ih po procentu poklapanja:
  /// pogođeni / traženi * 100.
  static List<RecipeSearchResult> searchByIngredients(
      List<Recipe> recipes,
      String rawIngredients,
      ) {
    final searched = parseIngredients(rawIngredients);
    if (searched.isEmpty) {
      return recipes
          .map((r) => RecipeSearchResult(
        recipe: r,
        matchedCount: 0,
        totalSearched: 0,
        matchPercentage: 0,
      ))
          .toList();
    }

    final results = <RecipeSearchResult>[];

    for (final recipe in recipes) {
      final recipeIngredientNames =
      recipe.ingredients.map((i) => i.name.toLowerCase()).toList();

      int matched = 0;
      for (final term in searched) {
        final hasMatch =
        recipeIngredientNames.any((name) => name.contains(term));
        if (hasMatch) matched++;
      }

      if (matched > 0) {
        final percentage = (matched / searched.length) * 100;
        results.add(
          RecipeSearchResult(
            recipe: recipe,
            matchedCount: matched,
            totalSearched: searched.length,
            matchPercentage: percentage,
          ),
        );
      }
    }

    // Sortiranje: prvo recepti s najvećim procentom poklapanja
    results.sort((a, b) => b.matchPercentage.compareTo(a.matchPercentage));
    return results;
  }
}