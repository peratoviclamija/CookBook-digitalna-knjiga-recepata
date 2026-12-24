import 'package:flutter/material.dart';

import '../models/recipe.dart';

IconData categoryIcon(String category) {
  switch (category) {
    case 'Doručak':
      return Icons.free_breakfast;
    case 'Večera':
      return Icons.dinner_dining;
    case 'Desert':
      return Icons.cake;
    default:
      return Icons.lunch_dining;
  }
}

class RecipeCard extends StatelessWidget {
  final Recipe recipe;
  final VoidCallback onTap;
  final Widget? trailing;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.onTap,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      color: scheme.surface,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: scheme.secondary.withValues(alpha: 0.5)),
      ),
      child: ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.all(10),
        leading: _Thumbnail(recipe: recipe),
        title: Text(
          recipe.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            '${recipe.category}  •  ${recipe.prepTime} min  •  ${recipe.servings} por.',
          ),
        ),
        trailing: trailing ?? const Icon(Icons.chevron_right),
      ),
    );
  }
}

class _Thumbnail extends StatelessWidget {
  final Recipe recipe;

  const _Thumbnail({required this.recipe});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final fallback = Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        color: scheme.secondary.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(categoryIcon(recipe.category), color: scheme.primary),
    );

    final url = recipe.imageUrl;
    if (url == null || url.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        url,
        width: 64,
        height: 64,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback,
      ),
    );
  }
}