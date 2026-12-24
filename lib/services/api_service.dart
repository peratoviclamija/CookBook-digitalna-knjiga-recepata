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
      final lowerName = name.toLowerCase();
      final measure = (meal['strMeasure$i'] as String?) ?? '';
      final (parsedQuantity, parsedUnit) = _parseMeasure(measure);
      final (quantity, unit) = _adjustUnit(
        lowerName,
        parsedQuantity,
        parsedUnit,
      );
      ingredients.add(
        Ingredient(name: lowerName, quantity: quantity, unit: unit),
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
    'gm': 'g',
    'gms': 'g',
    'gram': 'g',
    'grams': 'g',
    'kg': 'kg',
    'kgs': 'kg',
    'kilogram': 'kg',
    'kilograms': 'kg',
    'ml': 'ml',
    'millilitre': 'ml',
    'milliliter': 'ml',
    'millilitres': 'ml',
    'milliliters': 'ml',
    'l': 'l',
    'litre': 'l',
    'litres': 'l',
    'liter': 'l',
    'liters': 'l',
    'tbsp': 'kašika',
    'tbsps': 'kašika',
    'tbs': 'kašika',
    'tbl': 'kašika',
    'tbls': 'kašika',
    'tblsp': 'kašika',
    'tablespoon': 'kašika',
    'tablespoons': 'kašika',
    'tsp': 'kašičica',
    'tsps': 'kašičica',
    'tspn': 'kašičica',
    'teaspoon': 'kašičica',
    'teaspoons': 'kašičica',
    'cup': 'šolja',
    'cups': 'šolja',
    'pinch': 'prstohvat',
    'dash': 'prstohvat',
    'handful': 'šaka',
    'bunch': 'vezica',
  };

  static const Map<String, double> _pieceWeights = {
    'chicken breast': 200,
    'chicken thigh': 150,
    'chicken leg': 250,
    'drumstick': 120,
    'chicken wing': 80,
    'chicken': 1200,
    'salmon': 150,
    'cod': 150,
    'fish': 150,
    'steak': 250,
    'sausage': 80,
    'bacon': 30,
    'beef': 500,
    'lamb': 500,
    'pork': 500,
    'cheese': 100,
  };

  static const List<String> _nonMeatWords = [
    'stock',
    'broth',
    'cube',
    'powder',
    'sauce',
    'flavour',
    'flavor',
  ];

  static const List<String> _seasonings = [
    'salt',
    'black pepper',
    'white pepper',
    'cinnamon',
    'cumin',
    'coriander',
    'turmeric',
    'paprika',
    'cardamom',
    'nutmeg',
    'oregano',
    'thyme',
    'rosemary',
    'masala',
    'cayenne',
    'fennel',
    'fenugreek',
    'saffron',
    'allspice',
    'powder',
    'seeds',
  ];

  static const List<String> _spoonItems = [
    'oil',
    'sauce',
    'vinegar',
    'honey',
    'syrup',
    'paste',
    'puree',
    'mustard',
    'ketchup',
    'butter',
    'mayonnaise',
  ];

  static const List<String> _cupItems = [
    'water',
    'milk',
    'cream',
    'stock',
    'juice',
    'wine',
    'broth',
    'yogurt',
    'yoghurt',
    'flour',
    'sugar',
    'rice',
    'oats',
    'lentils',
    'pasta',
    'noodles',
    'chickpeas',
    'beans',
  ];

  (double, String) _parseMeasure(String raw) {
    final text = raw.trim().toLowerCase();
    final match = RegExp(
      r'^(\d+\s+\d+/\d+|\d+/\d+|\d+(?:[.,]\d+)?)\s*([a-z]+)?',
    ).firstMatch(text);

    if (match == null) {
      if (text.contains('pinch') || text.contains('dash')) {
        return (1.0, 'prstohvat');
      }
      return (0.0, 'po ukusu');
    }

    final quantity = _parseNumber(match.group(1)!);
    final word = match.group(2) ?? '';

    if (word == 'oz' || word == 'ounce' || word == 'ounces') {
      return ((quantity * 28.35).roundToDouble(), 'g');
    }
    if (word == 'lb' || word == 'lbs' || word == 'pound' || word == 'pounds') {
      return ((quantity * 453.6).roundToDouble(), 'g');
    }
    if (word == 'cl') {
      return (quantity * 10, 'ml');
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

  bool _hasWord(String text, String keyword) {
    return RegExp('\\b${RegExp.escape(keyword)}(s|es)?\\b').hasMatch(text);
  }

  bool _hasAny(String text, List<String> keywords) {
    for (final keyword in keywords) {
      if (_hasWord(text, keyword)) return true;
    }
    return false;
  }

  bool _isSeasoning(String name) {
    if (_hasAny(name, ['fresh', 'leaf', 'leave'])) return false;
    if (name == 'pepper') return true;
    return _hasAny(name, _seasonings);
  }

  (double, String) _adjustUnit(String name, double quantity, String unit) {
    if (unit != 'kom') return (quantity, unit);

    if (!_hasAny(name, _nonMeatWords)) {
      for (final entry in _pieceWeights.entries) {
        if (_hasWord(name, entry.key)) {
          final grams = (quantity * entry.value).roundToDouble();
          if (grams >= 1000) return (grams / 1000, 'kg');
          return (grams, 'g');
        }
      }
    }

    if (_isSeasoning(name)) return (quantity, 'kašičica');
    if (_hasAny(name, _spoonItems)) return (quantity, 'kašika');
    if (_hasAny(name, _cupItems)) return (quantity, 'šolja');
    return (quantity, 'kom');
  }
}