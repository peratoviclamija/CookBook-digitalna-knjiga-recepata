import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late Future<List<Recipe>> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _favoritesFuture = DatabaseHelper.instance.getFavoriteRecipes();
  }

  void _reload() {
    setState(() {
      _favoritesFuture = DatabaseHelper.instance.getFavoriteRecipes();
    });
  }

  Future<void> _openDetail(Recipe recipe) async {
    final id = recipe.id;
    if (id == null) return;
    final full = await DatabaseHelper.instance.getRecipeById(id);
    if (full == null || !mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: full)),
    );
    if (mounted) _reload();
  }

  Future<void> _removeFavorite(Recipe recipe) async {
    final id = recipe.id;
    if (id == null) return;
    await DatabaseHelper.instance.setFavorite(id, false);
    if (mounted) _reload();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Omiljeni recepti')),
      body: FutureBuilder<List<Recipe>>(
        future: _favoritesFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return const Center(child: Text('Greška pri učitavanju recepata.'));
          }
          final recipes = snapshot.data ?? [];
          if (recipes.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Još nemaš omiljenih recepata.\nDodaj ih srcem na ekranu recepta.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: recipes.length,
            itemBuilder: (context, index) {
              final recipe = recipes[index];
              return RecipeCard(
                recipe: recipe,
                onTap: () => _openDetail(recipe),
                trailing: IconButton(
                  tooltip: 'Ukloni iz omiljenih',
                  icon: Icon(Icons.favorite, color: scheme.primary),
                  onPressed: () => _removeFavorite(recipe),
                ),
              );
            },
          );
        },
      ),
    );
  }
}