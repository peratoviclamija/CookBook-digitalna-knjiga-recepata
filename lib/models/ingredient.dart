class Ingredient {
  final int? id;
  final int? recipeId;
  final String name;
  final double quantity;
  final String unit;

  const Ingredient({
    this.id,
    this.recipeId,
    required this.name,
    required this.quantity,
    required this.unit,
  });

  Ingredient copyWith({
    int? id,
    int? recipeId,
    String? name,
    double? quantity,
    String? unit,
  }) {
    return Ingredient(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'recipe_id': recipeId,
    'name': name,
    'quantity': quantity,
    'unit': unit,
  };

  factory Ingredient.fromMap(Map<String, dynamic> map) => Ingredient(
    id: map['id'] as int?,
    recipeId: map['recipe_id'] as int?,
    name: map['name'] as String,
    quantity: (map['quantity'] as num).toDouble(),
    unit: map['unit'] as String,
  );
}