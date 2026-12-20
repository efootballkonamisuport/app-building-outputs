import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../habit_actions.dart';
import '../models/habit.dart';
import '../state/habit_store.dart';
import '../widgets/empty_state.dart';
import '../widgets/habit_tile.dart';

class HabitsScreen extends StatelessWidget {
  const HabitsScreen({super.key, required this.store});

  final HabitStore store;

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Delete habit?'),
          content: Text(
            '"${habit.name}" and its history will be removed from this device.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !context.mounted) {
      return;
    }
    final int index = store.removeHabit(habit);
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${habit.name} removed'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () => store.restoreHabit(habit, index),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final DateTime today = DateTime.now();
    final int count = store.habits.length;

    return CustomScrollView(
      slivers: <Widget>[
        SliverAppBar.large(
          title: const Text('Habits'),
          actions: <Widget>[
            IconButton(
              tooltip: 'Add habit',
              onPressed: () => addHabitFromSheet(context, store),
              icon: const Icon(Icons.add),
            ),
            const SizedBox(width: 8),
          ],
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          sliver: SliverList(
            delegate: SliverChildListDelegate(<Widget>[
              Text(
                count == 1
                    ? '1 habit in your routine'
                    : '$count habits in your routine',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),
              if (count == 0)
                EmptyState(
                  icon: Icons.spa_rounded,
                  title: 'Build your routine',
                  message: 'Add a habit you want to repeat and it will show up '
                      'on your daily checklist.',
                  actionLabel: 'Create a habit',
                  onAction: () => addHabitFromSheet(context, store),
                )
              else ...<Widget>[
                for (final Habit habit in store.habits)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: HabitTile(
                      habit: habit,
                      done: store.isDone(habit, today),
                      streak: store.currentStreak(habit),
                      onToggle: () => toggleHabit(store, habit, today),
                      trailing: IconButton(
                        tooltip: 'Delete ${habit.name}',
                        onPressed: () => _confirmDelete(context, habit),
                        icon: const Icon(Icons.delete_outline_rounded),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                FilledButton.icon(
                  onPressed: () => addHabitFromSheet(context, store),
                  icon: const Icon(Icons.add),
                  label: const Text('New habit'),
                ),
              ],
            ]),
          ),
        ),
      ],
    );
  }
}
