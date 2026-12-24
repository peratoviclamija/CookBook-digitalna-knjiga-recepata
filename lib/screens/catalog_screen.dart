import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../services/recipes_notifier.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Recipe>> _recipesFuture;

  @override
  void initState() {
    super.initState();
    _recipesFuture = _load();
    recipesChanged.addListener(_reload);
  }

  @override
  void dispose() {
    recipesChanged.removeListener(_reload);
    super.dispose();
  }

  Future<List<Recipe>> _load() {
    return DatabaseHelper.instance.getAllRecipes(withIngredients: true);
  }

  void _reload() {
    setState(() {
      _recipesFuture = _load();
    });
  }

  Future<void> _openDetail(Recipe recipe) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
    );
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Katalog')),
      body: FutureBuilder<List<Recipe>>(
        future: _recipesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Greška pri učitavanju recepata.'));
          }
          final recipes = snapshot.data ?? [];
          if (recipes.isEmpty) {
            return const Center(child: Text('Još nema recepata.'));
          }
          return RefreshIndicator(
            onRefresh: () async {
              _reload();
              await _recipesFuture;
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: recipes.length,
              itemBuilder: (context, index) {
                final recipe = recipes[index];
                return RecipeCard(
                  recipe: recipe,
                  onTap: () => _openDetail(recipe),
                  trailing: recipe.isFavorite
                      ? Icon(Icons.favorite, color: scheme.primary)
                      : null,
                );
              },
            ),
          );
        },
      ),
    );
  }
}