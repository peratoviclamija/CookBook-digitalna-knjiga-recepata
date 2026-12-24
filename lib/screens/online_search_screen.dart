import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';
import '../widgets/recipe_card.dart';
import 'recipe_detail_screen.dart';

class OnlineSearchScreen extends StatefulWidget {
  const OnlineSearchScreen({super.key});

  @override
  State<OnlineSearchScreen> createState() => _OnlineSearchScreenState();
}

class _OnlineSearchScreenState extends State<OnlineSearchScreen> {
  final TextEditingController _controller = TextEditingController();
  final ApiService _api = ApiService();

  List<Recipe>? _results;
  String? _error;
  bool _loading = false;
  String _lastQuery = '';

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _controller.text.trim();
    if (query.isEmpty) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
      _lastQuery = query;
    });
    try {
      final found = await _api.searchByName(query);
      final merged = await _mergeWithLocal(found);
      if (!mounted) return;
      setState(() {
        _results = merged;
        _loading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.message;
        _results = null;
        _loading = false;
      });
    }
  }

  Future<List<Recipe>> _mergeWithLocal(List<Recipe> recipes) async {
    final db = DatabaseHelper.instance;
    final merged = <Recipe>[];
    for (final recipe in recipes) {
      final externalId = recipe.externalId;
      final local =
      externalId == null ? null : await db.getRecipeByExternalId(externalId);
      merged.add(local ?? recipe);
    }
    return merged;
  }

  Future<void> _openDetail(Recipe recipe) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => RecipeDetailScreen(recipe: recipe)),
    );
    final current = _results;
    if (current == null || !mounted) return;
    final merged = await _mergeWithLocal(current);
    if (!mounted) return;
    setState(() => _results = merged);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Online recepti')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
            child: TextField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              onSubmitted: (_) => _search(),
              decoration: InputDecoration(
                hintText: 'Pretraži online (npr. chicken, pasta)',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.arrow_forward),
                  onPressed: _search,
                ),
                filled: true,
                fillColor: scheme.surface,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(child: _buildBody(scheme)),
        ],
      ),
    );
  }

  Widget _buildBody(ColorScheme scheme) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    final error = _error;
    if (error != null) {
      return _Message(
        icon: Icons.wifi_off,
        text: error,
        actionLabel: 'Pokušaj ponovo',
        onAction: _search,
      );
    }
    final results = _results;
    if (results == null) {
      return const _Message(
        icon: Icons.public,
        text:
        'Upiši naziv jela na engleskom (npr. chicken) i pretraži online bazu recepata.',
      );
    }
    if (results.isEmpty) {
      return _Message(
        icon: Icons.search_off,
        text: 'Nema rezultata za "$_lastQuery".',
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      itemCount: results.length,
      itemBuilder: (context, index) {
        final recipe = results[index];
        return RecipeCard(
          recipe: recipe,
          onTap: () => _openDetail(recipe),
          trailing: recipe.id != null
              ? Icon(Icons.download_done, color: scheme.primary)
              : const Icon(Icons.cloud_outlined),
        );
      },
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scheme.secondary),
            const SizedBox(height: 12),
            Text(text, textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 16),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}