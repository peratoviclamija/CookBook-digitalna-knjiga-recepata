import 'package:flutter/foundation.dart';

final ValueNotifier<int> recipesChanged = ValueNotifier<int>(0);

void notifyRecipesChanged() {
  recipesChanged.value++;
}