import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/habit_editor_sheet.dart';
import '../widgets/habit_widgets.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _createHabit(BuildContext context) async {
    final saved = await showHabitEditor(context, store);
    if (!context.mounted || saved == null) {
      return;
    }
    _showMessage(context, '${saved.name} added to your checklist.');
  }

  Future<void> _editHabit(BuildContext context, Habit habit) async {
    final saved = await showHabitEditor(context, store, habit: habit);
    if (!context.mounted || saved == null) {
      return;
    }
    _showMessage(context, 'Habit updated.');
  }

  void _deleteHabit(BuildContext context, Habit habit) {
    HapticFeedback.mediumImpact();
    final removed = store.removeHabit(habit.id);
    if (removed == null) {
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text('${habit.name} deleted.'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            HapticFeedback.selectionClick();
            store.restoreHabit(removed);
          },
        ),
      ),
    );
  }

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final children = <Widget>[];

    if (store.isEmpty) {
      children.add(
        EmptyState(
          icon: Icons.checklist_rounded,
          title: 'No habits yet',
          message:
              'Your daily checklist is empty. Add the first habit you want to make a regular part of your day.',
          actionLabel: 'Create a habit',
          onAction: () => _createHabit(context),
        ),
      );
    } else {
      final count = store.totalCount;
      children.add(
        Text(
          '$count daily ${count == 1 ? 'habit' : 'habits'}',
          style: theme.textTheme.titleLarge?.copyWith(
            color: scheme.onSurface,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
      children.add(const SizedBox(height: 6));
      children.add(
        Text(
          'Shape a checklist that fits your day. Edit or remove habits anytime.',
          style: theme.textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      );
      children.add(const SizedBox(height: 16));
      children.add(
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: () => _createHabit(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('New habit'),
          ),
        ),
      );
      children.add(const SizedBox(height: 20));
      for (final habit in store.habits) {
        children.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ManageHabitCard(
              habit: habit,
              streak: store.currentStreak(habit),
              onEdit: () => _editHabit(context, habit),
              onDelete: () => _deleteHabit(context, habit),
            ),
          ),
        );
      }
    }

    return CustomScrollView(
      primary: false,
      slivers: <Widget>[
        const SliverAppBar.large(
          title: Text('Habits'),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          sliver: SliverList.list(children: children),
        ),
      ],
    );
  }
}

class _ManageHabitCard extends StatelessWidget {
  const _ManageHabitCard({
    required this.habit,
    required this.streak,
    required this.onEdit,
    required this.onDelete,
  });

  final Habit habit;
  final int streak;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final streakLabel = streak == 0
        ? 'No streak yet'
        : streak == 1
            ? '1 day streak'
            : '$streak day streak';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(14, 12, 4, 12),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
        border:
            Border.all(color: scheme.outlineVariant.withValues(alpha: 0.55)),
      ),
      child: Row(
        children: <Widget>[
          HabitGlyph(habit: habit, size: 48),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  habit.name,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: scheme.onSurface,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 10,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: <Widget>[
                    _Meta(
                      icon: habit.period.icon,
                      label: habit.period.label,
                    ),
                    _Meta(
                      icon: Icons.local_fire_department_rounded,
                      label: streakLabel,
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Edit ${habit.name}',
            onPressed: onEdit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Delete ${habit.name}',
            onPressed: onDelete,
            icon: Icon(Icons.delete_outline_rounded, color: scheme.error),
          ),
        ],
      ),
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 4),
        Flexible(
          child: Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
