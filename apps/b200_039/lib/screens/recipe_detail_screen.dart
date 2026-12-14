import 'package:flutter/material.dart';

import '../models/recipe.dart';
import '../state/recipe_box.dart';

class RecipeDetailScreen extends StatefulWidget {
  const RecipeDetailScreen({
    super.key,
    required this.box,
    required this.recipe,
  });

  final RecipeBox box;
  final Recipe recipe;

  @override
  State<RecipeDetailScreen> createState() => _RecipeDetailScreenState();
}

class _RecipeDetailScreenState extends State<RecipeDetailScreen> {
  final Set<int> _checkedIngredients = <int>{};

  void _toggleIngredient(int index) {
    setState(() {
      if (!_checkedIngredients.add(index)) {
        _checkedIngredients.remove(index);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme colors = theme.colorScheme;
    final Recipe recipe = widget.recipe;

    return Scaffold(
      appBar: AppBar(
        title: Text(recipe.name),
        actions: <Widget>[
          ListenableBuilder(
            listenable: widget.box,
            builder: (BuildContext context, Widget? child) {
              final bool isFavorite = widget.box.isFavorite(recipe.id);
              return IconButton(
                tooltip: isFavorite ? 'Remove from favorites' : 'Add to favorites',
                icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border),
                color: isFavorite ? colors.error : null,
                onPressed: () => widget.box.toggleFavorite(recipe.id),
              );
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: <Widget>[
          Container(
            height: 180,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[
                  colors.primaryContainer,
                  colors.tertiaryContainer,
                ],
              ),
            ),
            alignment: Alignment.center,
            child: Hero(
              tag: 'recipe-emoji-${recipe.id}',
              child: Text(
                recipe.emoji,
                style: const TextStyle(fontSize: 96),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            recipe.name,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            recipe.description,
            style: theme.textTheme.bodyLarge?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _InfoChip(icon: Icons.restaurant_menu, label: recipe.category),
              _InfoChip(
                icon: Icons.schedule,
                label: '${recipe.minutes} min',
              ),
              _InfoChip(
                icon: Icons.people_outline,
                label: 'Serves ${recipe.servings}',
              ),
            ],
          ),
          const SizedBox(height: 28),
          _SectionHeader(
            title: 'Ingredients',
            trailing: '${_checkedIngredients.length}/${recipe.ingredients.length}',
          ),
          const SizedBox(height: 4),
          Text(
            'Tap an ingredient to check it off.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 8),
          ...List<Widget>.generate(recipe.ingredients.length, (int index) {
            final bool checked = _checkedIngredients.contains(index);
            return CheckboxListTile(
              value: checked,
              onChanged: (_) => _toggleIngredient(index),
              controlAffinity: ListTileControlAffinity.leading,
              contentPadding: EdgeInsets.zero,
              dense: true,
              title: Text(
                recipe.ingredients[index],
                style: TextStyle(
                  decoration: checked ? TextDecoration.lineThrough : null,
                  color: checked ? colors.onSurfaceVariant : colors.onSurface,
                ),
              ),
            );
          }),
          const SizedBox(height: 20),
          const _SectionHeader(title: 'Method'),
          const SizedBox(height: 12),
          ...List<Widget>.generate(recipe.steps.length, (int index) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  CircleAvatar(
                    radius: 14,
                    backgroundColor: colors.primaryContainer,
                    child: Text(
                      '${index + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: colors.onPrimaryContainer,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      recipe.steps[index],
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colors = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(100),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 16, color: colors.onSurfaceVariant),
          const SizedBox(width: 6),
          Text(label, style: Theme.of(context).textTheme.labelMedium),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({required this.title, this.trailing});

  final String title;
  final String? trailing;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: <Widget>[
        Text(
          title,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (trailing != null)
          Text(
            trailing!,
            style: theme.textTheme.labelLarge?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
  }
}
