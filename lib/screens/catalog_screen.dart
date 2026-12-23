import 'package:flutter/material.dart';
import '../widgets/placeholder_screen.dart';

class CatalogScreen extends StatelessWidget {
  const CatalogScreen({super.key});

  @override
  Widget build(BuildContext context) =>
      const PlaceholderScreen(title: 'Katalog', icon: Icons.menu_book);
}