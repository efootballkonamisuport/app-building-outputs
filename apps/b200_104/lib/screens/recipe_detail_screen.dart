import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';
import '../state/recipe_scope.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({super.key, required this.recipeId});

  final String recipeId;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checked = <int>{};
  int? _servingsOverride;

  @override
  Widget build(BuildContext context) {
    final box = RecipeScope.of(context);
    final recipe = box.findById(widget.recipeId);
    final theme = Theme.of(context);

    if (recipe == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('This recipe is no longer available.')),
      );
    }

    final servings = _servingsOverride ?? recipe.servings;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.title),
        actions: [
          IconButton(
            tooltip: recipe.favorite ? 'Remove from favorites' : 'Add to favorites',
            onPressed: () => box.toggleFavorite(recipe.id),
            icon: Icon(
              recipe.favorite ? Icons.favorite : Icons.favorite_border,
              color: recipe.favorite ? theme.colorScheme.primary : null,
            ),
          ),
          IconButton(
            tooltip: 'Delete recipe',
            onPressed: () => _confirmDelete(context, box, recipe),
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'emoji-${recipe.id}',
                child: Container(
                  width: 88,
                  height: 88,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Text(
                    recipe.emoji,
                    style: const TextStyle(fontSize: 46),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.title,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _InfoChip(
                          icon: Icons.category_outlined,
                          label: recipe.category,
                        ),
                        _InfoChip(
                          icon: Icons.schedule,
                          label: '${recipe.minutes} min',
                        ),
                        _InfoChip(
                          icon: Icons.restaurant,
                          label: '${recipe.servings} servings',
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          _SectionTitle(
            title: 'Ingredients',
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  tooltip: 'Fewer servings',
                  onPressed: servings > 1
                      ? () => setState(() => _servingsOverride = servings - 1)
                      : null,
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text(
                  '$servings',
                  style: theme.textTheme.titleMedium,
                ),
                IconButton(
                  tooltip: 'More servings',
                  onPressed: () => setState(() => _servingsOverride = servings + 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Scaled for $servings ${servings == 1 ? 'serving' : 'servings'} '
            '(base recipe: ${recipe.servings})',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          for (var i = 0; i < recipe.ingredients.length; i++)
            CheckboxListTile(
              value: _checked.contains(i),
              onChanged: (checked) {
                setState(() {
                  if (checked ?? false) {
                    _checked.add(i);
                  } else {
                    _checked.remove(i);
                  }
                });
              },
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              title: Text(
                _scaledIngredient(recipe.ingredients[i], recipe.servings, servings),
                style: TextStyle(
                  decoration: _checked.contains(i)
                      ? TextDecoration.lineThrough
                      : null,
                ),
              ),
            ),
          const SizedBox(height: 24),
          const _SectionTitle(title: 'Steps'),
          const SizedBox(height: 8),
          for (var i = 0; i < recipe.steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 15,
                    backgroundColor: theme.colorScheme.secondaryContainer,
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: theme.colorScheme.onSecondaryContainer,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(
                        recipe.steps[i],
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 8),
          Center(
            child: Text(
              '${recipe.ingredients.length} ingredients \u00B7 '
              '${recipe.steps.length} steps',
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _scaledIngredient(
    String ingredient, int baseServings, int servings) {
    if (servings == baseServings || baseServings <= 0) {
      return ingredient;
    }
    final ratio = servings / baseServings;
    final match = RegExp(r'^(\d+(?:\.\d+)?|\d+/\d+)\s*(.*)$').firstMatch(ingredient);
    if (match == null) {
      return ingredient;
    }
    final raw = match.group(1)!;
    final rest = match.group(2)!;
    double value;
    if (raw.contains('/')) {
      final parts = raw.split('/');
      final numerator = double.tryParse(parts[0]) ?? 0;
      final denominator = double.tryParse(parts[1]) ?? 1;
      value = denominator == 0 ? 0 : numerator / denominator;
    } else {
      value = double.tryParse(raw) ?? 0;
    }
    final scaled = value * ratio;
    final rounded = (scaled * 4).round() / 4;
    final text = rounded == rounded.roundToDouble()
        ? rounded.toStringAsFixed(0)
        : rounded.toStringAsFixed(2).replaceFirst(RegExp(r'0+$'), '');
    return '$text $rest';
  }

  Future<void> _confirmDelete(
    BuildContext context,
    RecipeBox box,
    Recipe recipe,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete recipe?'),
        content: Text('"${recipe.title}" will be removed from your box.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      box.removeRecipe(recipe.id);
      Navigator.of(context).pop();
    }
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.trailing});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        const Spacer(),
        if (trailing != null) trailing!,
      ],
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: theme.colorScheme.onSurfaceVariant),
          const SizedBox(width: 5),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
