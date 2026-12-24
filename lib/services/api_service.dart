import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/ingredient.dart';
import '../models/recipe.dart';
import 'database_helper.dart';

class ApiException implements Exception {
  final String message;
  const ApiException(this.message);

  @override
  String toString() => message;
}

class ApiService {
  static const String _baseUrl = 'https://www.themealdb.com/api/json/v1/1';
  static const Duration _timeout = Duration(seconds: 10);

  Future<List<Recipe>> searchByName(String query) async {
    final name = query.trim();
    if (name.isEmpty) return [];

    final json = await _getJson(
      '$_baseUrl/search.php?s=${Uri.encodeQueryComponent(name)}',
    );
    final meals = json['meals'];
    if (meals == null) return [];

    return (meals as List)
        .map((m) => _mealToRecipe(m as Map<String, dynamic>))
        .toList();
  }

  Future<Recipe> saveRecipeLocally(Recipe recipe) async {
    final db = DatabaseHelper.instance;
    final externalId = recipe.externalId;
    if (externalId != null) {
      final existing = await db.getRecipeByExternalId(externalId);
      if (existing != null) return existing;
    }
    final id = await db.insertRecipe(recipe);
    return recipe.copyWith(id: id);
  }

  Future<Map<String, dynamic>> _getJson(String url) async {
    try {
      final response = await http.get(Uri.parse(url)).timeout(_timeout);
      if (response.statusCode != 200) {
        throw ApiException(
          'Server je vratio grešku (${response.statusCode}). Pokušaj ponovo.',
        );
      }
      return jsonDecode(utf8.decode(response.bodyBytes))
      as Map<String, dynamic>;
    } on ApiException {
      rethrow;
    } on SocketException {
      throw const ApiException(
        'Nema internet konekcije. Provjeri vezu i pokušaj ponovo.',
      );
    } on http.ClientException {
      throw const ApiException(
        'Nema internet konekcije. Provjeri vezu i pokušaj ponovo.',
      );
    } on TimeoutException {
      throw const ApiException('Zahtjev je istekao. Pokušaj ponovo.');
    } on FormatException {
      throw const ApiException('Neispravan odgovor servera.');
    }
  }

  Recipe _mealToRecipe(Map<String, dynamic> meal) {
    final ingredients = <Ingredient>[];
    for (var i = 1; i <= 20; i++) {
      final name = (meal['strIngredient$i'] as String?)?.trim() ?? '';
      if (name.isEmpty) continue;
      final measure = (meal['strMeasure$i'] as String?) ?? '';
      final (quantity, unit) = _parseMeasure(measure);
      ingredients.add(
        Ingredient(name: name.toLowerCase(), quantity: quantity, unit: unit),
      );
    }

    return Recipe(
      name: (meal['strMeal'] as String).trim(),
      category: _mapCategory(meal['strCategory'] as String?),
      servings: 4,
      prepTime: 30,
      instructions: ((meal['strInstructions'] as String?) ?? '')
          .replaceAll('\r\n', '\n')
          .trim(),
      imageUrl: meal['strMealThumb'] as String?,
      externalId: meal['idMeal'] as String?,
      ingredients: ingredients,
    );
  }

  String _mapCategory(String? apiCategory) {
    switch (apiCategory) {
      case 'Breakfast':
        return 'Doručak';
      case 'Dessert':
        return 'Desert';
      case 'Starter':
      case 'Side':
        return 'Večera';
      default:
        return 'Ručak';
    }
  }

  static const Map<String, String> _units = {
    'g': 'g',
    'gr': 'g',
    'gram': 'g',
    'grams': 'g',
    'kg': 'kg',
    'kilogram': 'kg',
    'ml': 'ml',
    'millilitre': 'ml',
    'milliliter': 'ml',
    'millilitres': 'ml',
    'milliliters': 'ml',
    'l': 'l',
    'litre': 'l',
    'liter': 'l',
    'tbsp': 'kašika',
    'tbs': 'kašika',
    'tablespoon': 'kašika',
    'tablespoons': 'kašika',
    'tsp': 'kašičica',
    'teaspoon': 'kašičica',
    'teaspoons': 'kašičica',
    'cup': 'šolja',
    'cups': 'šolja',
  };

  (double, String) _parseMeasure(String raw) {
    final text = raw.trim().toLowerCase();
    final match = RegExp(
      r'^(\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,]\d+)?)\s*([a-z]+)?',
    ).firstMatch(text);
    if (match == null) return (1.0, 'kom');

    final quantity = _parseNumber(match.group(1)!);
    final word = match.group(2) ?? '';

    if (word == 'oz' || word == 'ounce' || word == 'ounces') {
      return ((quantity * 28.35).roundToDouble(), 'g');
    }
    if (word == 'lb' || word == 'lbs' || word == 'pound' || word == 'pounds') {
      return ((quantity * 453.6).roundToDouble(), 'g');
    }
    return (quantity, _units[word] ?? 'kom');
  }

  double _parseNumber(String text) {
    var total = 0.0;
    for (final part in text.split(RegExp(r'\s+'))) {
      if (part.contains('/')) {
        final fraction = part.split('/');
        total += double.parse(fraction[0]) / double.parse(fraction[1]);
      } else {
        total += double.parse(part.replaceAll(',', '.'));
      }
    }
    return total;
  }
}