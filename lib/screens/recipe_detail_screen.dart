import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../utils/formatters.dart';
import '../widgets/recipe_card.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.recipe.isFavorite;
  }

  Future<void> _toggleFavorite() async {
    final id = widget.recipe.id;
    if (id == null) return;
    final value = !_isFavorite;
    await DatabaseHelper.instance.setFavorite(id, value);
    if (!mounted) return;
    setState(() => _isFavorite = value);
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(value ? 'Dodano u omiljene' : 'Uklonjeno iz omiljenih'),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipe = widget.recipe;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          if (recipe.id != null)
            IconButton(
              tooltip: _isFavorite ? 'Ukloni iz omiljenih' : 'Dodaj u omiljene',
              color: scheme.primary,
              icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
              onPressed: _toggleFavorite,
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Header(recipe: recipe),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(
                icon: categoryIcon(recipe.category),
                label: recipe.category,
              ),
              _InfoChip(
                icon: Icons.timer_outlined,
                label: '${recipe.prepTime} min',
              ),
              _InfoChip(
                icon: Icons.people_outline,
                label: 'Porcije: ${recipe.servings}',
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Sastojci', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          _IngredientList(recipe: recipe),
          const SizedBox(height: 24),
          Text('Priprema', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(
            recipe.instructions,
            style: textTheme.bodyLarge?.copyWith(height: 1.5),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final Recipe recipe;

  const _Header({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      height: 160,
      width: double.infinity,
      decoration: BoxDecoration(
        color: scheme.secondary.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Icon(
        categoryIcon(recipe.category),
        size: 64,
        color: scheme.primary,
      ),
    );

    final url = recipe.imageUrl;
    if (url == null || url.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Image.network(
        url,
        height: 200,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoChip({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Chip(
      avatar: Icon(icon, size: 18, color: scheme.primary),
      label: Text(label),
      backgroundColor: scheme.secondary.withValues(alpha: 0.3),
      side: BorderSide.none,
    );
  }
}

class _IngredientList extends StatelessWidget {
  final Recipe recipe;

  const _IngredientList({required this.recipe});

  @override
  Widget build(BuildContext context) {
    if (recipe.ingredients.isEmpty) {
      return const Text('Nema unesenih sastojaka.');
    }
    final scheme = Theme.of(context).colorScheme;
    return Container(
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        children: [
          for (var i = 0; i < recipe.ingredients.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(capitalize(recipe.ingredients[i].name))),
                  Text(
                    '${formatQuantity(recipe.ingredients[i].quantity)} ${recipe.ingredients[i].unit}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            if (i < recipe.ingredients.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}