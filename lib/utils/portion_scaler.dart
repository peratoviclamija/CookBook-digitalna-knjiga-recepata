import '../models/ingredient.dart';

class PortionScaler {
  /// Izračunava skaliranu količinu po formuli:
  /// nova količina = količina * željene porcije / originalne porcije
  static double scaleQuantity({
    required double originalQuantity,
    required int originalServings,
    required int desiredServings,
  }) {
    if (originalServings <= 0 || desiredServings <= 0) {
      return originalQuantity;
    }
    return originalQuantity * desiredServings / originalServings;
  }

  /// Vraća novu listu sastojaka sa preračunatim količinama.
  static List<Ingredient> scaleIngredients({
    required List<Ingredient> ingredients,
    required int originalServings,
    required int desiredServings,
  }) {
    if (originalServings <= 0 ||
        desiredServings <= 0 ||
        originalServings == desiredServings) {
      return ingredients;
    }

    return ingredients
        .map(
          (item) => item.copyWith(
        quantity: scaleQuantity(
          originalQuantity: item.quantity,
          originalServings: originalServings,
          desiredServings: desiredServings,
        ),
      ),
    )
        .toList();
  }

  /// Lijepo formatira broj za prikaz (npr. 2.0 -> "2", 1.5 -> "1.5", 0.3333 -> "0.33").
  static String formatQuantity(double value) {
    if (value == value.roundToDouble()) {
      return value.toInt().toString();
    }
    final formatted = value.toStringAsFixed(2);
    return formatted.replaceFirst(RegExp(r'\.?0+$'), '');
  }
}