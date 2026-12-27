import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../services/recipes_notifier.dart';
import '../utils/recipe_search.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

enum _SearchMode { byName, byIngredients }

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  late Future<List<Recipe>> _recipesFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _SearchMode _searchMode = _SearchMode.byName;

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

  void _switchMode(_SearchMode mode) {
    if (_searchMode == mode) return;
    setState(() {
      _searchMode = mode;
      _searchController.clear();
      _searchQuery = '';
    });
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

          final isIngredientSearch =
              _searchMode == _SearchMode.byIngredients &&
                  _searchQuery.trim().isNotEmpty;

          final List<RecipeSearchResult> results = _searchMode == _SearchMode.byName
              ? RecipeSearch.filterByName(recipes, _searchQuery)
              .map((r) => RecipeSearchResult(
            recipe: r,
            matchedCount: 0,
            totalSearched: 0,
            matchPercentage: 0,
          ))
              .toList()
              : RecipeSearch.searchByIngredients(recipes, _searchQuery);

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        ChoiceChip(
                          label: const Text('Po nazivu'),
                          selected: _searchMode == _SearchMode.byName,
                          onSelected: (_) => _switchMode(_SearchMode.byName),
                        ),
                        const SizedBox(width: 8),
                        ChoiceChip(
                          label: const Text('Po sastojcima'),
                          selected: _searchMode == _SearchMode.byIngredients,
                          onSelected: (_) =>
                              _switchMode(_SearchMode.byIngredients),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: _searchMode == _SearchMode.byName
                            ? 'Pretraži recepte po nazivu...'
                            : 'Unesi sastojke (npr. jaja, brašno, mlijeko)',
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
                  ],
                ),
              ),
              Expanded(
                child: results.isEmpty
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
                    itemCount: results.length,
                    itemBuilder: (context, index) {
                      final item = results[index];
                      final recipe = item.recipe;
                      final Widget? trailing = isIngredientSearch
                          ? Chip(
                        label: Text(
                          '${item.matchPercentage.round()}%',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        backgroundColor:
                        scheme.primaryContainer,
                        visualDensity: VisualDensity.compact,
                      )
                          : (recipe.isFavorite
                          ? Icon(
                        Icons.favorite,
                        color: scheme.primary,
                      )
                          : null);

                      return RecipeCard(
                        recipe: recipe,
                        onTap: () => _openDetail(recipe),
                        trailing: trailing,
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