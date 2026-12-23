class ShoppingItem {
  final int? id;
  final String name;
  final double quantity;
  final String unit;
  final bool isBought;

  const ShoppingItem({
    this.id,
    required this.name,
    required this.quantity,
    required this.unit,
    this.isBought = false,
  });

  ShoppingItem copyWith({
    int? id,
    String? name,
    double? quantity,
    String? unit,
    bool? isBought,
  }) {
    return ShoppingItem(
      id: id ?? this.id,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      isBought: isBought ?? this.isBought,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'quantity': quantity,
    'unit': unit,
    'is_bought': isBought ? 1 : 0,
  };

  factory ShoppingItem.fromMap(Map<String, dynamic> map) => ShoppingItem(
    id: map['id'] as int?,
    name: map['name'] as String,
    quantity: (map['quantity'] as num).toDouble(),
    unit: map['unit'] as String,
    isBought: (map['is_bought'] as int? ?? 0) == 1,
  );
}