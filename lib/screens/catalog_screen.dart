import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../services/recipes_notifier.dart';
import '../utils/recipe_search.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Recipe>> _recipesFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _recipesFuture = _load();
    recipesChanged.addListener(_reload);
  }

  @override
  void dispose() {
    recipesChanged.removeListener(_reload);
    _searchController.dispose();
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

          final filteredRecipes =
          RecipeSearch.filterByName(recipes, _searchQuery);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Pretraži recepte po nazivu...',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchQuery.isNotEmpty
                        ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _searchQuery = '');
                      },
                    )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    isDense: true,
                  ),
                  onChanged: (value) {
                    setState(() => _searchQuery = value);
                  },
                ),
              ),
              Expanded(
                child: filteredRecipes.isEmpty
                    ? const Center(
                  child: Text('Nema recepata koji odgovaraju pretrazi.'),
                )
                    : RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await _recipesFuture;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: filteredRecipes.length,
                    itemBuilder: (context, index) {
                      final recipe = filteredRecipes[index];
                      return RecipeCard(
                        recipe: recipe,
                        onTap: () => _openDetail(recipe),
                        trailing: recipe.isFavorite
                            ? Icon(Icons.favorite, color: scheme.primary)
                            : null,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}