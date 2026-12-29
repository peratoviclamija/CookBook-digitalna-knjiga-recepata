import 'package:flutter/material.dart';

import '../models/ingredient.dart';
import '../models/recipe.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import '../services/recipes_notifier.dart';
import '../utils/formatters.dart';
import '../utils/portion_scaler.dart';
import '../widgets/recipe_card.dart';
import 'recipe_form_screen.dart';

class RecipeDetailScreen extends StatefulWidget {
  final Recipe recipe;

  const RecipeDetailScreen({super.key, required this.recipe});

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  late Recipe _recipe;
  late bool _isFavorite;
  late int _desiredServings;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _recipe = widget.recipe;
    _isFavorite = widget.recipe.isFavorite;
    _desiredServings = widget.recipe.servings > 0 ? widget.recipe.servings : 1;
  }

  void _showMessage(String text) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
  }

  void _changeServings(int delta) {
    final next = _desiredServings + delta;
    if (next < 1 || next > 99) return;
    setState(() => _desiredServings = next);
  }

  void _resetServings() {
    setState(() {
      _desiredServings = _recipe.servings > 0 ? _recipe.servings : 1;
    });
  }

  Future<void> _toggleFavorite() async {
    final id = _recipe.id;
    if (id == null) return;
    final value = !_isFavorite;
    await DatabaseHelper.instance.setFavorite(id, value);
    if (!mounted) return;
    setState(() => _isFavorite = value);
    _showMessage(value ? 'Dodano u omiljene' : 'Uklonjeno iz omiljenih');
  }

  Future<void> _editRecipe() async {
    final updated = await Navigator.of(context).push<Recipe>(
      MaterialPageRoute(
        builder: (_) => RecipeFormScreen(recipe: _recipe),
      ),
    );
    if (updated == null) return;

    await DatabaseHelper.instance.updateRecipe(updated);
    notifyRecipesChanged();
    if (!mounted) return;
    setState(() {
      _recipe = updated;
      _isFavorite = updated.isFavorite;
      _desiredServings = updated.servings > 0 ? updated.servings : 1;
    });
    _showMessage('Recept je uspješno izmijenjen');
  }

  Future<void> _deleteRecipe() async {
    final id = _recipe.id;
    if (id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Brisanje recepta'),
        content: Text(
          'Da li ste sigurni da želite obrisati recept "${_recipe.name}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Otkaži'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Obriši'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    await DatabaseHelper.instance.deleteRecipe(id);
    notifyRecipesChanged();
    if (!mounted) return;
    Navigator.of(context).pop();
  }

  Future<void> _saveOffline() async {
    setState(() => _saving = true);
    final saved = await ApiService().saveRecipeLocally(_recipe);
    notifyRecipesChanged();
    if (!mounted) return;
    setState(() {
      _recipe = saved;
      _isFavorite = saved.isFavorite;
      _desiredServings = saved.servings > 0 ? saved.servings : 1;
      _saving = false;
    });
    _showMessage('Recept je spremljen i dostupan offline');
  }

  @override
  Widget build(BuildContext context) {
    final recipe = _recipe;
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final scaledIngredients = PortionScaler.scaleIngredients(
      ingredients: recipe.ingredients,
      originalServings: recipe.servings,
      desiredServings: _desiredServings,
    );
    final isScaled = _desiredServings != recipe.servings;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: [
          if (recipe.id != null) ...[
            IconButton(
              tooltip: _isFavorite ? 'Ukloni iz omiljenih' : 'Dodaj u omiljene',
              color: scheme.primary,
              icon: Icon(_isFavorite ? Icons.favorite : Icons.favorite_border),
              onPressed: _toggleFavorite,
            ),
            IconButton(
              tooltip: 'Izmijeni recept',
              icon: const Icon(Icons.edit_outlined),
              onPressed: _editRecipe,
            ),
            IconButton(
              tooltip: 'Obriši recept',
              icon: const Icon(Icons.delete_outline),
              onPressed: _deleteRecipe,
            ),
          ],
        ],
      ),
      bottomNavigationBar: recipe.id == null
          ? SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: FilledButton.icon(
            onPressed: _saving ? null : _saveOffline,
            icon: const Icon(Icons.download),
            label: Text(_saving ? 'Spremanje...' : 'Spremi za offline'),
          ),
        ),
      )
          : null,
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
                label: 'Porcije: $_desiredServings',
              ),
            ],
          ),
          const SizedBox(height: 16),
          _PortionScalerCard(
            originalServings: recipe.servings,
            desiredServings: _desiredServings,
            isScaled: isScaled,
            onDecrement: () => _changeServings(-1),
            onIncrement: () => _changeServings(1),
            onReset: _resetServings,
          ),
          const SizedBox(height: 24),
          Text('Sastojci', style: textTheme.titleLarge),
          const SizedBox(height: 8),
          _IngredientList(ingredients: scaledIngredients),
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

class _PortionScalerCard extends StatelessWidget {
  final int originalServings;
  final int desiredServings;
  final bool isScaled;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onReset;

  const _PortionScalerCard({
    required this.originalServings,
    required this.desiredServings,
    required this.isScaled,
    required this.onDecrement,
    required this.onIncrement,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: scheme.secondary.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Prilagodi porcije',
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (isScaled)
                  Text(
                    'Original: $originalServings',
                    style: textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (isScaled)
            TextButton(
              onPressed: onReset,
              child: const Text('Resetuj'),
            ),
          IconButton.outlined(
            onPressed: desiredServings > 1 ? onDecrement : null,
            icon: const Icon(Icons.remove),
            tooltip: 'Smanji broj porcija',
            visualDensity: VisualDensity.compact,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              '$desiredServings',
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton.outlined(
            onPressed: desiredServings < 99 ? onIncrement : null,
            icon: const Icon(Icons.add),
            tooltip: 'Povećaj broj porcija',
            visualDensity: VisualDensity.compact,
          ),
        ],
      ),
    );
  }
}

class _IngredientList extends StatelessWidget {
  final List<Ingredient> ingredients;

  const _IngredientList({required this.ingredients});

  @override
  Widget build(BuildContext context) {
    if (ingredients.isEmpty) {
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
          for (var i = 0; i < ingredients.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  Expanded(child: Text(capitalize(ingredients[i].name))),
                  Text(
                    formatAmount(
                      ingredients[i].quantity,
                      ingredients[i].unit,
                    ),
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ],
              ),
            ),
            if (i < ingredients.length - 1) const Divider(height: 1),
          ],
        ],
      ),
    );
  }
}