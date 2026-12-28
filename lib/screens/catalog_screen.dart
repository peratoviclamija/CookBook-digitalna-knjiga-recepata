import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/database_helper.dart';
import '../services/recipes_notifier.dart';
import '../utils/recipe_search.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';
import 'recipe_form_screen.dart';

enum _SearchMode { byName, byIngredients }

class CatalogScreen extends StatefulWidget {
  const CatalogScreen({super.key});

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  static const List<String> _categories = [
    'doručak',
    'ručak',
    'večera',
    'desert',
  ];
  static const List<int> _maxTimes = [15, 30, 45, 60];

  late Future<List<Recipe>> _recipesFuture;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  _SearchMode _searchMode = _SearchMode.byName;
  String? _selectedCategory;
  int? _selectedMaxTime;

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

  Future<void> _addRecipe() async {
    final newRecipe = await Navigator.of(context).push<Recipe>(
      MaterialPageRoute(builder: (_) => const RecipeFormScreen()),
    );
    if (newRecipe == null) return;

    await DatabaseHelper.instance.insertRecipe(newRecipe);
    notifyRecipesChanged();
    if (!mounted) return;
    _reload();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Recept je uspješno dodan'),
        duration: Duration(seconds: 2),
      ),
    );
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
      floatingActionButton: FloatingActionButton(
        onPressed: _addRecipe,
        tooltip: 'Dodaj novi recept',
        child: const Icon(Icons.add),
      ),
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

          // 1. Prvo primjenjujemo filtere kategorije i vremena (FR4)
          final filteredByMeta = RecipeSearch.applyFilters(
            recipes,
            category: _selectedCategory,
            maxPrepTime: _selectedMaxTime,
          );

          // 2. Zatim primjenjujemo pretragu po nazivu ili sastojcima (FR3)
          final isIngredientSearch =
              _searchMode == _SearchMode.byIngredients &&
                  _searchQuery.trim().isNotEmpty;

          final List<RecipeSearchResult> results =
          _searchMode == _SearchMode.byName
              ? RecipeSearch.filterByName(filteredByMeta, _searchQuery)
              .map((r) => RecipeSearchResult(
            recipe: r,
            matchedCount: 0,
            totalSearched: 0,
            matchPercentage: 0,
          ))
              .toList()
              : RecipeSearch.searchByIngredients(
            filteredByMeta,
            _searchQuery,
          );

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
                    const SizedBox(height: 8),
                    // Filter kategorije
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          FilterChip(
                            label: const Text('Sve'),
                            selected: _selectedCategory == null,
                            onSelected: (_) {
                              setState(() => _selectedCategory = null);
                            },
                          ),
                          const SizedBox(width: 6),
                          ..._categories.map(
                                (cat) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: Text(
                                  cat[0].toUpperCase() + cat.substring(1),
                                ),
                                selected: _selectedCategory == cat,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedCategory = selected ? cat : null;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 4),
                    // Filter maksimalnog vremena pripreme
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          const Padding(
                            padding: EdgeInsets.only(right: 6),
                            child: Icon(Icons.timer_outlined, size: 18),
                          ),
                          FilterChip(
                            label: const Text('Bilo koje vrijeme'),
                            selected: _selectedMaxTime == null,
                            onSelected: (_) {
                              setState(() => _selectedMaxTime = null);
                            },
                          ),
                          const SizedBox(width: 6),
                          ..._maxTimes.map(
                                (minutes) => Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: FilterChip(
                                label: Text('≤ $minutes min'),
                                selected: _selectedMaxTime == minutes,
                                onSelected: (selected) {
                                  setState(() {
                                    _selectedMaxTime =
                                    selected ? minutes : null;
                                  });
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: results.isEmpty
                    ? const Center(
                  child: Text('Nema recepata koji odgovaraju filterima.'),
                )
                    : RefreshIndicator(
                  onRefresh: () async {
                    _reload();
                    await _recipesFuture;
                  },
                  child: ListView.builder(
                    padding: const EdgeInsets.fromLTRB(12, 12, 12, 80),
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
                        backgroundColor: scheme.primaryContainer,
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