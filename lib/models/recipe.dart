import 'ingredient.dart';

class Recipe {
  final int? id;
  final String name;
  final String category; // doručak, ručak, večera, desert
  final int servings;
  final int prepTime; // u minutama
  final String instructions;
  final bool isFavorite;
  final String? imageUrl;
  final String? externalId; // idMeal iz TheMealDB (null za lokalne recepte)
  final List<Ingredient> ingredients;

  const Recipe({
    this.id,
    required this.name,
    required this.category,
    required this.servings,
    required this.prepTime,
    required this.instructions,
    this.isFavorite = false,
    this.imageUrl,
    this.externalId,
    this.ingredients = const [],
  });

  Recipe copyWith({
    int? id,
    String? name,
    String? category,
    int? servings,
    int? prepTime,
    String? instructions,
    bool? isFavorite,
    String? imageUrl,
    String? externalId,
    List<Ingredient>? ingredients,
  }) {
    return Recipe(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      servings: servings ?? this.servings,
      prepTime: prepTime ?? this.prepTime,
      instructions: instructions ?? this.instructions,
      isFavorite: isFavorite ?? this.isFavorite,
      imageUrl: imageUrl ?? this.imageUrl,
      externalId: externalId ?? this.externalId,
      ingredients: ingredients ?? this.ingredients,
    );
  }

  /// Sastojci se čuvaju u posebnoj tabeli, pa nisu u ovoj mapi.
  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'category': category,
    'servings': servings,
    'prep_time': prepTime,
    'instructions': instructions,
    'is_favorite': isFavorite ? 1 : 0,
    'image_url': imageUrl,
    'external_id': externalId,
  };

  factory Recipe.fromMap(
      Map<String, dynamic> map, {
        List<Ingredient> ingredients = const [],
      }) {
    return Recipe(
      id: map['id'] as int?,
      name: map['name'] as String,
      category: map['category'] as String,
      servings: map['servings'] as int,
      prepTime: map['prep_time'] as int,
      instructions: map['instructions'] as String,
      isFavorite: (map['is_favorite'] as int? ?? 0) == 1,
      imageUrl: map['image_url'] as String?,
      externalId: map['external_id'] as String?,
      ingredients: ingredients,
    );
  }
}