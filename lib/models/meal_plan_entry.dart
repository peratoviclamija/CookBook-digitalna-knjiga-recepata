class MealPlanEntry {
  final int? id;
  final int recipeId;
  final int day; // 1 = ponedjeljak ... 7 = nedjelja

  const MealPlanEntry({
    this.id,
    required this.recipeId,
    required this.day,
  });

  static const List<String> dayNames = [
    'Ponedjeljak',
    'Utorak',
    'Srijeda',
    'Četvrtak',
    'Petak',
    'Subota',
    'Nedjelja',
  ];

  String get dayName => dayNames[day - 1];

  Map<String, dynamic> toMap() => {
    'id': id,
    'recipe_id': recipeId,
    'day': day,
  };

  factory MealPlanEntry.fromMap(Map<String, dynamic> map) => MealPlanEntry(
    id: map['id'] as int?,
    recipeId: map['recipe_id'] as int,
    day: map['day'] as int,
  );
}