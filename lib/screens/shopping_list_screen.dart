import 'package:flutter/material.dart';
import '../widgets/placeholder_screen.dart';

class ShoppingListScreen extends StatelessWidget {
  const ShoppingListScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'Lista za kupovinu', icon: Icons.shopping_cart);
}